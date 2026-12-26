import 'dart:io';

import 'package:defulo/core/database/schema.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    UsuariosLocal,
    FazendasLocal,
    TalhoesLocal,
    SafrasLocal,
    EventosManejosLocal,
    // Módulo: Inspeção Fitossanitária e Caderno de Monitoramento
    InspecoesCampoLocal,
    // Tabelas de controle de sincronização
    SyncQueue,
    SyncLog,
    IdMapping,
    SyncMetadata,
  ],
)
class DeFuloDatabase extends _$DeFuloDatabase {
  DeFuloDatabase._(super.e);

  /// Banco isolado para testes automatizados.
  DeFuloDatabase.paraTeste(super.e);

  /// Abre o banco local da pessoa com este id no servidor.
  static Future<DeFuloDatabase> doUsuario(int usuarioId) async =>
      DeFuloDatabase._(
          NativeDatabase.createInBackground(await _arquivoDe(usuarioId)));

  static Future<File> _arquivoDe(int usuarioId) async => File(path.join(
      (await getApplicationDocumentsDirectory()).path, 'defulo_$usuarioId.db'));

  /// Fotos dos laudos feitos por esta pessoa neste aparelho.
  static Future<Directory> pastaDeFotos(int usuarioId) async =>
      Directory(path.join((await getApplicationDocumentsDirectory()).path,
          'defulo_${usuarioId}_fotos'));

  /// Apaga do aparelho tudo o que é desta pessoa. Feche o banco antes.
  static Future<void> apagarDoUsuario(int usuarioId) async {
    final banco = (await _arquivoDe(usuarioId)).path;
    // O SQLite pode deixar arquivos auxiliares com dados ao lado do banco.
    for (final sufixo in ['', '-wal', '-shm', '-journal']) {
      final arquivo = File('$banco$sufixo');
      if (arquivo.existsSync()) await arquivo.delete();
    }
    final fotos = await pastaDeFotos(usuarioId);
    if (fotos.existsSync()) await fotos.delete(recursive: true);
  }

  @override
  int get schemaVersion => 6; // v6: safras e custo dos eventos

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          // Executar migração inicial
          await m.createAll();

          // Inicializar metadados de sync
          await into(syncMetadata).insert(
            SyncMetadataCompanion(
              key: const Value('last_sync_timestamp'),
              value: const Value('1970-01-01T00:00:00Z'),
              updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
            ),
          );
          await into(syncMetadata).insert(
            SyncMetadataCompanion(
              key: const Value('device_id'),
              value: Value(_generateDeviceId()),
              updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
            ),
          );
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // v1 → v2: Módulo de Inspeção Fitossanitária
          // Dispositivos já instalados recebem a nova tabela de forma segura.
          if (from < 2) {
            await m.createTable(inspecoesCampoLocal);
          }
          // v2 → v3: Fazenda/Talhão/Evento/Usuário passam a ser gravados de
          // verdade (antes só existiam como mock na UI). O app ainda não tinha
          // sido lançado com dados reais nessas tabelas, então recriamos com o
          // novo formato de colunas em vez de escrever uma migração de dados.
          if (from < 3) {
            await m.deleteTable(usuariosLocal.actualTableName);
            await m.deleteTable(fazendasLocal.actualTableName);
            await m.deleteTable(talhoesLocal.actualTableName);
            await m.deleteTable(eventosManejosLocal.actualTableName);
            await m.createTable(usuariosLocal);
            await m.createTable(fazendasLocal);
            await m.createTable(talhoesLocal);
            await m.createTable(eventosManejosLocal);
          }
          if (from < 4) {
            // Quem vem da v1 já criou a tabela com estas colunas.
            if (from >= 2) {
              await m.addColumn(
                  inspecoesCampoLocal, inspecoesCampoLocal.fotoUrl);
              await m.addColumn(
                  inspecoesCampoLocal, inspecoesCampoLocal.responsavelNome);
              await m.addColumn(
                  inspecoesCampoLocal, inspecoesCampoLocal.responsavelCrea);
            }
          }
          if (from < 5) {
            if (from >= 2) {
              await m.addColumn(
                  inspecoesCampoLocal, inspecoesCampoLocal.amostragens);
            }
          }
          if (from < 6) {
            await m.createTable(safrasLocal);
            // Quem vem de antes já criou as tabelas com estas colunas.
            if (from >= 3) {
              await m.addColumn(eventosManejosLocal, eventosManejosLocal.custo);
              await m.addColumn(
                  eventosManejosLocal, eventosManejosLocal.safraId);
            }
            if (from >= 2) {
              await m.addColumn(
                  inspecoesCampoLocal, inspecoesCampoLocal.safraId);
            }
            // Baixa tudo de novo, para preencher o que já foi recebido.
            await (update(syncMetadata)
                  ..where((t) => t.key.equals('last_sync_timestamp')))
                .write(const SyncMetadataCompanion(
                    value: Value('1970-01-01T00:00:00Z')));
          }
        },
      );

  // =========================================================================
  // QUERIES AUXILIARES
  // =========================================================================

  /// Obter todos os itens pendentes de sincronização, na ordem em que foram feitos
  Future<List<SyncQueueData>> getPendingItems() {
    return (select(syncQueue)
          ..where((tbl) => tbl.status.isNotIn(['SUCCESS']))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.id)]))
        .get();
  }

  // =========================================================================
  // IDs LOCAIS × IDs DO SERVIDOR
  // =========================================================================
  //
  // O id de uma linha local (SQLite) não é o id do registro no servidor.
  // A ligação entre os dois fica em id_mapping, com a chave "TIPO:idLocal".

  static String _chaveLocal(String tipo, int idLocal) => '$tipo:$idLocal';

  /// Registra que a linha local [idLocal] é o registro [idRemoto] do servidor.
  Future<void> vincularIds(String tipo, int idLocal, int idRemoto) async {
    await into(idMapping).insertOnConflictUpdate(
      IdMappingCompanion(
        localUuid: Value(_chaveLocal(tipo, idLocal)),
        remoteId: Value(idRemoto),
        entityType: Value(tipo),
        syncedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  /// Id no servidor, ou null se o registro ainda não foi enviado.
  Future<int?> idRemotoDe(String tipo, int idLocal) async {
    final linha = await (select(idMapping)
          ..where((tbl) => tbl.localUuid.equals(_chaveLocal(tipo, idLocal))))
        .getSingleOrNull();
    return linha?.remoteId;
  }

  /// Id da linha local, ou null se o registro nunca chegou a este aparelho.
  Future<int?> idLocalDe(String tipo, int idRemoto) async {
    final linha = await (select(idMapping)
          ..where((tbl) =>
              tbl.entityType.equals(tipo) & tbl.remoteId.equals(idRemoto))
          ..limit(1))
        .getSingleOrNull();
    return linha == null ? null : int.parse(linha.localUuid.split(':').last);
  }

  /// Desfaz a ligação quando o registro deixa de existir.
  Future<void> desvincularIds(String tipo, int idLocal) async {
    await (delete(idMapping)
          ..where((tbl) => tbl.localUuid.equals(_chaveLocal(tipo, idLocal))))
        .go();
  }

  /// Id local da safra aberta do talhão, onde entram os registros novos.
  Future<int?> safraAbertaDe(int talhaoId) async {
    final linha = await (select(safrasLocal)
          ..where((t) => t.talhaoId.equals(talhaoId) & t.encerradaEm.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.id)])
          ..limit(1))
        .getSingleOrNull();
    return linha?.id;
  }

  /// Apaga a safra e solta os eventos e laudos dela.
  Future<void> excluirSafraLocal(int id) => transaction(() async {
        await (update(eventosManejosLocal)..where((t) => t.safraId.equals(id)))
            .write(const EventosManejosLocalCompanion(safraId: Value(null)));
        await (update(inspecoesCampoLocal)..where((t) => t.safraId.equals(id)))
            .write(const InspecoesCampoLocalCompanion(safraId: Value(null)));
        await (delete(safrasLocal)..where((t) => t.id.equals(id))).go();
      });

  /// Atualizar status de um item da fila
  Future<void> updateSyncQueueStatus(
    int id,
    String status, {
    String? errorMessage,
  }) {
    return (update(syncQueue)..where((tbl) => tbl.id.equals(id))).write(
      SyncQueueCompanion(
        status: Value(status),
        errorMessage: Value(errorMessage),
        lastAttemptAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  /// Incrementar retry count
  Future<void> incrementRetryCount(int id) async {
    final item = await (select(syncQueue)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    if (item != null) {
      await (update(syncQueue)..where((tbl) => tbl.id.equals(id))).write(
        SyncQueueCompanion(
          retryCount: Value(item.retryCount + 1),
        ),
      );
    }
  }

  /// Obter metadata de sincronização
  Future<String?> getMetadata(String key) async {
    final result = await (select(syncMetadata)
          ..where((tbl) => tbl.key.equals(key)))
        .getSingleOrNull();
    return result?.value;
  }

  /// Atualizar metadata de sincronização
  Future<void> setMetadata(String key, String value) async {
    await into(syncMetadata).insertOnConflictUpdate(
      SyncMetadataCompanion(
        key: Value(key),
        value: Value(value),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  /// Obter último timestamp de sincronização
  Future<DateTime> getLastSyncTimestamp() async {
    final metadata = await getMetadata('last_sync_timestamp');
    return DateTime.parse(metadata ?? '1970-01-01T00:00:00Z');
  }

  /// Atualizar último timestamp de sincronização
  Future<void> setLastSyncTimestamp(DateTime timestamp) async {
    await setMetadata(
      'last_sync_timestamp',
      timestamp.toUtc().toIso8601String(),
    );
  }

  /// Obter Device ID
  Future<String> getDeviceId() async {
    final deviceId = await getMetadata('device_id');
    return deviceId ?? _generateDeviceId();
  }

  Stream<int> _watchTotal(Expression<bool> filtro) {
    final total = syncQueue.id.count();
    return (selectOnly(syncQueue)
          ..addColumns([total])
          ..where(filtro))
        .map((linha) => linha.read(total)!)
        .watchSingle()
        .distinct();
  }

  /// Total de itens que nunca foram recusados e ainda esperam envio.
  Stream<int> watchPendentes() =>
      _watchTotal(syncQueue.status.equals('PENDING'));

  /// Total de itens que ainda não chegaram ao servidor, inclusive os recusados.
  Stream<int> watchNaoEnviados() =>
      _watchTotal(syncQueue.status.equals('SUCCESS').not());

  /// Itens recusados pelo servidor, do mais antigo para o mais novo.
  Stream<List<SyncQueueData>> watchRecusados() {
    return (select(syncQueue)
          ..where((tbl) => tbl.status.isIn(['ERROR', 'CONFLICT']))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.id)]))
        .watch();
  }

  /// Data do último pull completo, ou null se nunca houve.
  Stream<DateTime?> watchLastSyncTimestamp() {
    return (select(syncMetadata)
          ..where((tbl) => tbl.key.equals('last_sync_timestamp')))
        .watchSingleOrNull()
        .map((linha) {
      final data = linha == null ? null : DateTime.tryParse(linha.value);
      return data == null || data.year <= 1970 ? null : data;
    });
  }

  /// Limpar fila de sync concluída
  Future<void> clearSuccessfulItems() async {
    await (delete(syncQueue)..where((tbl) => tbl.status.equals('SUCCESS')))
        .go();
  }

  // =========================================================================
  // QUERIES — INSPEÇÃO FITOSSANITÁRIA
  // =========================================================================

  /// Listar inspeções de campo de um talhão específico,
  /// ordenadas por data de criação (mais recentes primeiro).
  Stream<List<InspecoesCampoLocalData>> watchInspecoesByTalhao(int talhaoId) {
    return (select(inspecoesCampoLocal)
          ..where((tbl) => tbl.talhaoId.equals(talhaoId))
          ..orderBy([
            (tbl) => OrderingTerm(
                  expression: tbl.createdAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .watch();
  }

  /// Listar todas as inspeções, ordenadas por data de criação desc.
  Stream<List<InspecoesCampoLocalData>> watchTodasInspecoes() {
    return (select(inspecoesCampoLocal)
          ..orderBy([
            (tbl) => OrderingTerm(
                  expression: tbl.createdAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .watch();
  }

  /// Atualizar o status de sincronização de uma inspeção após o push
  /// bem-sucedido ao servidor. Preenche também o [idRemote] recebido.
  Future<void> updateInspecaoSyncStatus(
    int localId,
    String status, {
    int? idRemote,
  }) {
    return (update(inspecoesCampoLocal)..where((tbl) => tbl.id.equals(localId)))
        .write(
      InspecoesCampoLocalCompanion(
        statusSync: Value(status),
        idRemote: Value(idRemote),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  /// Contar laudos com sincronização pendente — útil para badge na navbar.
  Future<int> countInspecoesPendentes() {
    return (select(inspecoesCampoLocal)
          ..where((tbl) => tbl.statusSync.equals('PENDING')))
        .get()
        .then((list) => list.length);
  }
}

// ============================================================================
// FUNÇÕES AUXILIARES
// ============================================================================

String _generateDeviceId() {
  // Em produção, gerar UUIDv4 e armazenar permanentemente
  // Por enquanto, usar package uuid
  return 'device_${DateTime.now().millisecondsSinceEpoch}';
}
