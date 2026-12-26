import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:drift/drift.dart';
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

// ============================================================================
// REPOSITORY — Inspeção Fitossanitária (Local-First)
// ============================================================================

/// Repositório responsável pela persistência local das inspeções de campo.
///
/// Arquitetura Local-First:
/// 1. [salvarInspecao] → salva no SQLite (Drift) em < 10ms → retorna imediatamente
/// 2. Cria entrada na [SyncQueue] com status 'PENDING'
/// 3. O [SyncEngine] (em background via WorkManager) envia ao servidor quando
///    houver conectividade disponível
///
/// O agrônomo NUNCA fica esperando por uma chamada de rede.
class InspecaoRepository {
  final DeFuloDatabase _db;
  final Logger _logger = Logger();
  final Uuid _uuid = const Uuid();

  InspecaoRepository(this._db);

  // ---------------------------------------------------------------------------
  // WRITE — Salvar Inspeção (Local-First)
  // ---------------------------------------------------------------------------

  /// Salva um laudo de inspeção fitossanitária localmente.
  ///
  /// Garante a atomicidade: ou ambas as inserções (laudo + fila de sync)
  /// acontecem, ou nenhuma. Usa transação Drift para isso.
  ///
  /// Retorna o ID local gerado pelo SQLite.
  Future<int> salvarInspecao(InspecaoLocal inspecao) async {
    _logger.i('📋 [Inspeção] Salvando laudo localmente...');

    final agora = DateTime.now().toUtc().toIso8601String();
    // UUID v4 identifica unicamente esta inspeção para idempotência no servidor
    final localId = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      // ------------------------------------------------------------------
      // PASSO 1: Inserir o laudo no banco local
      // Acontece instantaneamente — não depende de rede
      // ------------------------------------------------------------------
      final safraId = await _db.safraAbertaDe(inspecao.talhaoId);
      final inspecaoId = await _db.into(_db.inspecoesCampoLocal).insert(
            InspecoesCampoLocalCompanion(
              fazendaId: Value(inspecao.fazendaId),
              talhaoId: Value(inspecao.talhaoId),
              estagioFenologico:
                  Value(inspecao.estagioFenologico.name.toUpperCase()),
              nivelInfestacao:
                  Value(inspecao.nivelInfestacao.name.toUpperCase()),
              pragas: Value(jsonEncode(inspecao.pragas)),
              amostragens: Value(inspecao.amostragens.isEmpty
                  ? null
                  : jsonEncode(inspecao.amostragens)),
              observacoesTecnicas: Value(inspecao.observacoesTecnicas),
              recomendacaoManejo: Value(inspecao.recomendacaoManejo),
              statusSync: const Value('PENDING'),
              latitude: Value(inspecao.latitude),
              longitude: Value(inspecao.longitude),
              fotoPathLocal: Value(inspecao.fotoPathLocal),
              safraId: Value(safraId),
              createdAt: Value(agora),
              updatedAt: Value(agora),
            ),
          );

      _logger.i('✅ [Inspeção] Laudo #$inspecaoId salvo no SQLite local');

      // ------------------------------------------------------------------
      // PASSO 2: Enfileirar na SyncQueue para envio ao servidor
      // O SyncEngine vai processar esta fila quando houver internet
      // ------------------------------------------------------------------
      final payload = inspecao.toSyncQueuePayload(
        localId: localId,
        deviceId: deviceId,
      );
      // Adiciona o ID local do SQLite no payload para mapeamento posterior
      payload['localDbId'] = inspecaoId;
      payload['safraId'] = safraId;

      final payloadJson = jsonEncode(payload);

      // Calcula checksum SHA-256 do payload para verificação de integridade
      // (V5 do SyncEngine)
      final checksum = _calcularChecksum(payloadJson);

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('inspecao_fitossanitaria'),
              entityIdLocal: Value(localId),
              operation: const Value('CREATE'),
              payload: Value(payloadJson),
              status: const Value('PENDING'),
              checksum: Value(checksum),
              originDevice: Value(deviceId),
              createdAt: Value(agora),
            ),
          );

      _logger.i(
        '📤 [Inspeção] Enfileirado na SyncQueue '
        '(entityType: inspecao_fitossanitaria, localId: $localId)',
      );

      return inspecaoId;
    });
  }

  // ---------------------------------------------------------------------------
  // READ — Streams Reativos
  // ---------------------------------------------------------------------------

  /// Retorna um [Stream] reativo das inspeções de um talhão específico.
  ///
  /// A UI se atualiza automaticamente sempre que novos laudos são salvos
  /// ou quando o status de sincronização muda — sem polling manual.
  Stream<List<InspecoesCampoLocalData>> watchInspecoesByTalhao(int talhaoId) {
    _logger.d('👁️ [Inspeção] Observando inspeções do talhão $talhaoId');
    return _db.watchInspecoesByTalhao(talhaoId);
  }

  /// Retorna um [Stream] reativo de todas as inspeções.
  /// Usado na [LaudosListScreen] que mostra o caderno completo do agrônomo.
  Stream<List<InspecoesCampoLocalData>> watchTodasInspecoes() {
    _logger.d('👁️ [Inspeção] Observando todos os laudos do caderno');
    return _db.watchTodasInspecoes();
  }

  /// Conta inspeções pendentes de sincronização.
  /// Útil para exibir badge de notificação na bottom navigation.
  Future<int> contarPendentes() => _db.countInspecoesPendentes();

  // ---------------------------------------------------------------------------
  // UPDATE — Atualizar Status Após Sync
  // ---------------------------------------------------------------------------

  /// Chamado pelo [SyncEngine] após push bem-sucedido ao servidor.
  /// Atualiza o status visual de nuvem na lista de laudos.
  Future<void> marcarComoSincronizado(int localId, int remoteId) async {
    _logger
        .i('☁️ [Inspeção] Laudo #$localId sincronizado → remoteId: $remoteId');
    await _db.updateInspecaoSyncStatus(
      localId,
      'SYNCED',
      idRemote: remoteId,
    );
  }

  /// Marca uma inspeção como erro de sincronização.
  Future<void> marcarComoErro(int localId) async {
    _logger.w('❌ [Inspeção] Erro ao sincronizar laudo #$localId');
    await _db.updateInspecaoSyncStatus(localId, 'ERROR');
  }

  // ---------------------------------------------------------------------------
  // UTILIDADES PRIVADAS
  // ---------------------------------------------------------------------------

  /// SHA-256 do payload, conferido pelo SyncEngine antes do envio.
  String _calcularChecksum(String payload) =>
      sha256.convert(utf8.encode(payload)).toString();
}
