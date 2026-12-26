import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:defulo/core/connectivity/connectivity_service.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/sync/conflict/conflict_resolver.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';

/// Motor principal de sincronização offline-first
///
/// Orquestra:
/// 1. Verificações de conectividade (4 camadas)
/// 2. Processamento de fila de sync com validações (V1-V8)
/// 3. Resolução de conflitos
/// 4. Pull remoto de dados atualizados
/// 5. O que falhar continua na fila para a próxima sincronização
class SyncEngine {
  final DeFuloDatabase _db;
  final Dio _dio;
  final ConnectivityService _connectivityService;
  final String _baseUrl;
  final Logger _logger = Logger();

  // Estados do sync
  bool _isSyncing = false;
  SyncEngineState _estado = SyncEngineState.idle;
  late StreamController<SyncEngineState> _stateController;
  late StreamController<SyncProgress> _progressController;

  SyncEngine({
    required DeFuloDatabase db,
    required Dio dio,
    required ConnectivityService connectivityService,
    required String baseUrl,
  })  : _db = db,
        _dio = dio,
        _connectivityService = connectivityService,
        _baseUrl = baseUrl {
    _stateController = StreamController<SyncEngineState>.broadcast();
    _progressController = StreamController<SyncProgress>.broadcast();
  }

  bool get isSyncing => _isSyncing;
  Stream<SyncEngineState> get stateStream => _stateController.stream;
  Stream<SyncProgress> get progressStream => _progressController.stream;

  /// Iniciar sincronização completa
  ///
  /// Fluxo:
  /// 1. [V1] Verificar conectividade
  /// 2. [V2] Verificar servidor
  /// 3. [V3] Verificar autenticação
  /// 4. [V4] Verificar qualidade de conexão
  /// 5. Processar fila de itens pendentes
  /// 6. Fazer push ao servidor
  /// 7. Fazer pull de atualizações
  /// 8. Atualizar cache local
  /// 9. Finalizar e notificar
  ///
  /// Devolve como terminou.
  Future<SyncEngineState> startSync() async {
    if (_isSyncing) {
      _logger.w('⏳ Sincronização já em andamento');
      return _estado;
    }

    _isSyncing = true;
    final syncId = const Uuid().v4();
    final startTime = DateTime.now().toUtc();

    try {
      _logger.i('🔄 INICIANDO SINCRONIZAÇÃO (ID: $syncId)');
      _emitState(SyncEngineState.syncing);

      // CRIAÇÃO DO LOG
      final syncLogId = await _db.into(_db.syncLog).insert(
            SyncLogCompanion(
              syncId: Value(syncId),
              startedAt: Value(startTime.toIso8601String()),
              status: const Value('RUNNING'),
            ),
          );

      // VERIFICAÇÕES PRÉ-SYNC
      final isConnected = await _performConnectivityChecks();
      if (!isConnected) {
        _logger.w('❌ SYNC ABORTADA: Sem conectividade');
        await _finalizeSyncLog(syncLogId, 'FAILED');
        _emitState(SyncEngineState.offline);
        return _estado;
      }

      // ALERTAR SE CONEXÃO INSTÁVEL
      if (_connectivityService.shouldAlertUserAboutInstability()) {
        _logger.w('⚠️ Latência alta: ${_connectivityService.latencyMs}ms');
        _emitState(SyncEngineState.unstableConnection);
      }

      // BUSCAR ITENS PENDENTES
      final pendingItems = await _db.getPendingItems();
      _logger.i('📋 ${pendingItems.length} itens pendentes encontrados');

      // PROCESSAR CADA ITEM
      int successCount = 0;
      int conflictCount = 0;
      int errorCount = 0;
      bool interrompida = false;
      final descartados = <int>{};

      for (int i = 0; i < pendingItems.length; i++) {
        final item = pendingItems[i];
        if (descartados.contains(item.id)) continue;
        _emitProgress(
          current: i + 1,
          total: pendingItems.length,
          currentItemId: item.localId,
        );

        try {
          // V5: VERIFICAR CHECKSUM
          final checksumValid = await _verifyChecksum(item);
          if (!checksumValid) {
            _logger.w(
              '⚠️ [V5] Checksum divergente para ${item.localId} '
              '- Payload foi alterado localmente',
            );
            // Atualizar payload e checksum
            await _updateItemChecksum(item.id);
          }

          final envio = await _prepararEnvio(item, pendingItems, descartados);
          if (envio == null) {
            _logger.i(
                '✅ ${item.localId} nunca chegou ao servidor - nada a excluir');
            await _db.updateSyncQueueStatus(item.id, 'SUCCESS');
            successCount++;
            continue;
          }

          // V7: VERIFICAR CONFLITO DE VERSÃO (OCC)
          final hasConflict = await _checkVersionConflict(item);
          if (hasConflict) {
            _logger
                .w('⚠️ [V7] Conflito de versão detectado para ${item.localId}');
            conflictCount++;

            // Aplicar estratégia de resolução
            await _resolveConflict(item);
            continue;
          }

          // EXECUTAR OPERAÇÃO NO SERVIDOR
          final result = await _executeRemoteOperation(item, envio);

          if (result.success) {
            // V8: VERIFICAÇÃO DE RESPOSTA HTTP BEM-SUCEDIDA
            _logger.i('✅ [V8] ${item.operation} ${item.entityType} '
                '${item.localId} sincronizado com sucesso');

            // Atualizar ID remoto se for CREATE
            if (item.operation == 'CREATE' && result.remoteId != null) {
              final idLocal =
                  _parseJsonPayload(item.payload)['localDbId'] as int?;
              if (idLocal != null) {
                await _db.vincularIds(_tipo(item), idLocal, result.remoteId!);
              }

              // Para inspeção fitossanitária, atualizar a tabela de inspeções local
              if (item.entityType == 'inspecao_fitossanitaria') {
                final payload = _parseJsonPayload(item.payload);
                final localDbId = payload['localDbId'] as int?;
                if (localDbId != null) {
                  await _db.updateInspecaoSyncStatus(
                    localDbId,
                    'SYNCED',
                    idRemote: result.remoteId!,
                  );
                }
              }
            }

            await _db.updateSyncQueueStatus(item.id, 'SUCCESS');
            if (item.operation == 'DELETE') {
              final idLocal = _parseJsonPayload(item.payload)['id'] as int;
              await _descartarPendentes(
                  _tipo(item), idLocal, pendingItems, descartados);
              await _db.desvincularIds(_tipo(item), idLocal);
            } else if (item.operation == 'UPDATE') {
              // As outras edições foram junto com esta.
              final idLocal = _parseJsonPayload(item.payload)['id'] as int;
              for (final edicao
                  in _edicoesPendentes(_tipo(item), idLocal, pendingItems)) {
                descartados.add(edicao.id);
                await _db.updateSyncQueueStatus(edicao.id, 'SUCCESS');
              }
            }
            successCount++;
          } else {
            // Tratamento de erros específicos (V8)
            await _handleRemoteOperationError(item, result);
            errorCount++;
            // Sem rede ou sem sessão, os próximos falhariam do mesmo jeito.
            if (result.isNetworkError || result.statusCode == 401) {
              interrompida = true;
              break;
            }
          }
        } catch (e) {
          _logger.e('❌ Erro ao sincronizar item ${item.localId}', error: e);

          if (item.entityType == 'inspecao_fitossanitaria') {
            final payload = _parseJsonPayload(item.payload);
            final localDbId = payload['localDbId'] as int?;
            if (localDbId != null) {
              await _db.updateInspecaoSyncStatus(localDbId, 'ERROR');
            }
          }

          await _db.updateSyncQueueStatus(
            item.id,
            'ERROR',
            errorMessage: e is StateError ? e.message : e.toString(),
          );
          await _db.incrementRetryCount(item.id);
          errorCount++;
        }
      }

      // PULL REMOTO (após push bem-sucedido)
      // Sem rede não dá para saber se o servidor recebeu o item; baixar agora
      // poderia duplicar um registro que acabou de ser criado lá.
      bool baixou = false;
      if (!interrompida) {
        _logger.i('📥 Iniciando pull de dados atualizados do servidor');
        baixou = await _performPullSync();
      }

      await _db.clearSuccessfulItems();

      // FINALIZAR LOG
      await _finalizeSyncLog(
        syncLogId,
        interrompida ? 'FAILED' : 'DONE',
        pendingItems.length,
        successCount,
        conflictCount,
        errorCount,
      );

      // DETERMINAR ESTADO FINAL
      if (interrompida) {
        _logger.w('⚠️ SINCRONIZAÇÃO INTERROMPIDA: o restante fica na fila');
        _emitState(SyncEngineState.offline);
      } else if (errorCount == 0 && conflictCount == 0 && baixou) {
        _logger.i('✅ SINCRONIZAÇÃO CONCLUÍDA COM SUCESSO');
        _emitState(SyncEngineState.done);
      } else if (successCount > 0) {
        _logger.w('⚠️ SINCRONIZAÇÃO PARCIALMENTE CONCLUÍDA '
            '($errorCount erros, $conflictCount conflitos)');
        _emitState(SyncEngineState.partial);
      } else {
        _logger.e('❌ SINCRONIZAÇÃO FALHOU COMPLETAMENTE');
        _emitState(SyncEngineState.error);
      }
    } catch (e) {
      _logger.e('❌ Erro crítico durante sincronização', error: e);
      _emitState(SyncEngineState.error);
    } finally {
      _isSyncing = false;
    }
    return _estado;
  }

  /// VERIFICAÇÕES PRÉ-SYNC (V1-V4)
  Future<bool> _performConnectivityChecks() async {
    _logger.i('🔌 Realizando verificações de conectividade (V1-V4)');
    return _connectivityService.isOnline;
  }

  /// V5: VERIFICAR CHECKSUM DO PAYLOAD
  Future<bool> _verifyChecksum(SyncQueueData item) async {
    if (item.checksum.isEmpty) return true;
    final payload = _parseJsonPayload(item.payload);
    final payloadJson = jsonEncode(payload);
    final calculated = sha256.convert(utf8.encode(payloadJson)).toString();
    return item.checksum == calculated;
  }

  /// Tipo da entidade como o servidor conhece.
  String _tipo(SyncQueueData item) => item.entityType.toUpperCase();

  /// Monta o payload trocando os ids locais (SQLite) pelos ids do servidor.
  ///
  /// Devolve null quando não há o que enviar: exclusão de um registro que nunca
  /// chegou ao servidor. Lança [StateError] se falta enviar o registro pai.
  Future<Map<String, dynamic>?> _prepararEnvio(
    SyncQueueData item,
    List<SyncQueueData> fila,
    Set<int> descartados,
  ) async {
    final tipo = _tipo(item);
    final payload = _parseJsonPayload(item.payload);

    if (item.operation != 'DELETE') {
      // Junta as edições pendentes do registro, da mais antiga para a mais
      // nova: a correção vai junto com o que foi recusado antes.
      final idLocal = (payload['localDbId'] ?? payload['id']) as int;
      for (final edicao in _edicoesPendentes(tipo, idLocal, fila)) {
        payload.addAll(_parseJsonPayload(edicao.payload));
      }
      if (item.operation == 'CREATE') payload.remove('id');
    }

    if (item.operation != 'CREATE') {
      final idLocal = payload['id'] as int;
      final idRemoto = await _db.idRemotoDe(tipo, idLocal);
      if (idRemoto == null && item.operation == 'DELETE') {
        await _descartarPendentes(tipo, idLocal, fila, descartados);
        return null;
      }
      if (idRemoto == null) {
        throw StateError('O cadastro deste registro ainda não foi enviado.');
      }
      payload['id'] = idRemoto;
    }

    const pais = {
      'fazendaId': 'FAZENDA',
      'talhaoId': 'TALHAO',
      'produtorId': 'USUARIO',
    };
    for (final MapEntry(key: campo, value: tipoPai) in pais.entries) {
      final idPai = payload[campo] as int?;
      if (idPai == null) continue;
      final idRemoto = await _db.idRemotoDe(tipoPai, idPai);
      if (idRemoto == null) {
        throw StateError('$tipoPai deste registro ainda não foi enviado.');
      }
      payload[campo] = idRemoto;
    }

    final safraId = payload['safraId'] as int?;
    if (safraId != null) {
      final safra = await (_db.select(_db.safrasLocal)
            ..where((t) => t.id.equals(safraId)))
          .getSingleOrNull();
      final idRemoto = await _db.idRemotoDe('SAFRA', safraId);
      if (safra != null && idRemoto == null) {
        throw StateError('A safra deste registro ainda não foi enviada.');
      }
      // Null se ela foi excluída depois: o servidor escolhe a que está aberta.
      payload['safraId'] = idRemoto;
    }

    // A foto só vira texto aqui: guardada na fila, ela pesaria no banco.
    final foto = payload.remove('fotoPathLocal') as String?;
    if (foto != null) {
      final arquivo = File(foto);
      if (arquivo.existsSync()) {
        payload['fotoBase64'] = base64Encode(await arquivo.readAsBytes());
      } else {
        _logger.w('Foto do laudo não encontrada no aparelho: $foto');
      }
    }

    // No servidor, pulverização é o tipo APLICACAO.
    if (tipo == 'EVENTO' && payload['tipo'] == 'PULVERIZACAO') {
      payload['tipo'] = 'APLICACAO';
    }
    return payload;
  }

  /// O registro foi excluído: criação e edições pendentes dele não podem mais
  /// ser enviadas, ou ficariam na fila com erro para sempre.
  Future<void> _descartarPendentes(
    String tipo,
    int idLocal,
    List<SyncQueueData> fila,
    Set<int> descartados,
  ) async {
    for (final outro in fila) {
      if (!_eDoRegistro(outro, tipo, idLocal)) continue;
      descartados.add(outro.id);
      await _db.updateSyncQueueStatus(outro.id, 'SUCCESS');
    }
  }

  Iterable<SyncQueueData> _edicoesPendentes(
          String tipo, int idLocal, List<SyncQueueData> fila) =>
      fila.where((item) =>
          item.operation == 'UPDATE' && _eDoRegistro(item, tipo, idLocal));

  bool _eDoRegistro(SyncQueueData item, String tipo, int idLocal) {
    if (_tipo(item) != tipo) return false;
    final payload = _parseJsonPayload(item.payload);
    return (payload['localDbId'] ?? payload['id']) == idLocal;
  }

  /// V7: VERIFICAR CONFLITO DE VERSÃO (OCC)
  Future<bool> _checkVersionConflict(SyncQueueData item) async {
    // CREATE não tem versão conflitante
    if (item.operation == 'CREATE') return false;

    try {
      // Buscar versão remota do recurso
      // Assumindo endpoint GET /api/{entityType}/{id}
      // response deveria ter campo 'version'
      // if (remoteVersion > localVersion) → conflito
      return false; // TODO: Implementar após ter endpoints backend
    } catch (e) {
      return false;
    }
  }

  /// RESOLVER CONFLITO USANDO ESTRATÉGIA CONFIGURADA
  Future<void> _resolveConflict(SyncQueueData item) async {
    // Obter resolver para aplicação futura quando resolução automática estiver ativa
    final _ = ConflictResolverFactory.getDefaultResolver(item.entityType);

    // TODO: Buscar dados remotos e aplicar resolver
    // await resolver.resolve(...)
    _logger.w('⏳ Conflito aguardando resolução manual');
    await _db.updateSyncQueueStatus(item.id, 'CONFLICT');
  }

  /// EXECUTAR OPERAÇÃO NO SERVIDOR
  Future<RemoteOperationResult> _executeRemoteOperation(
    SyncQueueData item,
    Map<String, dynamic> payload,
  ) async {
    try {
      final pushRequest = {
        'deviceId': item.originDevice,
        'items': [
          {
            'localId': item.entityIdLocal,
            'entityType': _tipo(item),
            'operation': item.operation.toUpperCase(),
            'payload': payload,
            'localVersion': item.localVersion,
            'checksum':
                sha256.convert(utf8.encode(jsonEncode(payload))).toString(),
          }
        ]
      };

      final response = await _dio.post<dynamic>(
        '$_baseUrl/api/sync/push',
        data: pushRequest,
        options: Options(receiveTimeout: const Duration(seconds: 10)),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['items'] is List) {
          final results = data['items'] as List;
          if (results.isNotEmpty) {
            final firstResult = results[0] as Map<String, dynamic>;
            final status = firstResult['status'] as String?;
            if (status == 'SUCCESS') {
              return RemoteOperationResult(
                success: true,
                remoteId: firstResult['remoteId'] as int?,
              );
            } else if (status == 'CONFLICT') {
              return RemoteOperationResult(
                success: false,
                statusCode: 409,
                errorMessage: firstResult['errorMessage'] as String? ??
                    'Conflito detectado',
              );
            } else {
              return RemoteOperationResult(
                success: false,
                statusCode: 400,
                errorMessage:
                    firstResult['errorMessage'] as String? ?? 'Erro no envio',
              );
            }
          }
        }
        // Resposta fora do formato esperado não garante que o item foi salvo.
        return RemoteOperationResult(
          success: false,
          statusCode: 400,
          errorMessage: 'Resposta inesperada do servidor',
        );
      }

      return RemoteOperationResult(
        success: false,
        statusCode: response.statusCode,
        errorMessage: 'Erro ${response.statusCode}',
      );
    } on DioException catch (e) {
      return RemoteOperationResult(
        success: false,
        statusCode: e.response?.statusCode,
        errorMessage: e.message,
        isNetworkError: e.response == null,
      );
    } catch (e) {
      return RemoteOperationResult(
        success: false,
        errorMessage: e.toString(),
      );
    }
  }

  /// V8: TRATAMENTO DE ERROS HTTP
  Future<void> _handleRemoteOperationError(
    SyncQueueData item,
    RemoteOperationResult result,
  ) async {
    final statusCode = result.statusCode;

    // Se for inspeção, atualiza a tabela local para sinalizar erro
    if (item.entityType == 'inspecao_fitossanitaria') {
      final payload = _parseJsonPayload(item.payload);
      final localDbId = payload['localDbId'] as int?;
      if (localDbId != null) {
        await _db.updateInspecaoSyncStatus(localDbId, 'ERROR');
      }
    }

    switch (statusCode) {
      case 401:
        _logger.w('❌ [V8] 401 Unauthorized - Sessão expirada');
        // O cliente HTTP já tentou renovar o token; o item espera um novo login.
        break;

      case 409:
        _logger.w('❌ [V8] 409 Conflict - Conflito detectado');
        await _db.updateSyncQueueStatus(item.id, 'CONFLICT');
        break;

      case 422:
        _logger.e('❌ [V8] 422 Unprocessable - Dados inválidos');
        await _db.updateSyncQueueStatus(
          item.id,
          'ERROR',
          errorMessage: 'Dados inválidos',
        );
        break;

      case null:
      case 500:
      case 502:
      case 503:
        _logger
            .w('❌ [V8] Erro de servidor ${statusCode ?? "N/A"} - fica na fila');
        await _db.incrementRetryCount(item.id);
        break;

      default:
        if (result.isNetworkError) {
          _logger.w('❌ [V8] Erro de rede - fica na fila');
          await _db.incrementRetryCount(item.id);
        } else {
          _logger.e('❌ [V8] Item recusado: ${result.errorMessage}');
          await _db.updateSyncQueueStatus(
            item.id,
            'ERROR',
            errorMessage: result.errorMessage,
          );
          if (item.operation == 'DELETE') await _trazerDeVolta(item);
        }
    }
  }

  /// O servidor recusou a exclusão, mas a linha já saiu do aparelho. Baixa tudo
  /// de novo para o registro reaparecer; sem vínculo, a exclusão é descartada
  /// na próxima sincronização.
  Future<void> _trazerDeVolta(SyncQueueData item) async {
    await _db.desvincularIds(
        _tipo(item), _parseJsonPayload(item.payload)['id'] as int);
    await _db.setLastSyncTimestamp(DateTime.utc(1970));
  }

  /// PULL REMOTO: BUSCAR DADOS ATUALIZADOS DO SERVIDOR
  ///
  /// Devolve false se algo não pôde ser baixado ou gravado. Nesse caso a data
  /// do último pull não avança, e os mesmos itens voltam na próxima vez.
  Future<bool> _performPullSync() async {
    try {
      final lastSyncTime = await _db.getLastSyncTimestamp();

      final response = await _dio.get<dynamic>(
        '$_baseUrl/api/sync/pull',
        queryParameters: {'since': lastSyncTime.toIso8601String()},
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final serverTimestamp = data['serverTimestamp'] as String?;
        final items = data['items'] as List<dynamic>? ?? [];

        var tudoGravado = true;
        for (final rawItem in items) {
          if (rawItem is Map<String, dynamic>) {
            tudoGravado = await _processPulledItem(rawItem) && tudoGravado;
          }
        }

        if (serverTimestamp != null && tudoGravado) {
          await _db.setLastSyncTimestamp(DateTime.parse(serverTimestamp));
        }

        _logger.i('✅ Pull remoto concluído com ${items.length} itens');
        return tudoGravado;
      }
      return false;
    } catch (e) {
      _logger.w('⚠️ Erro ao fazer pull remoto: $e');
      return false;
    }
  }

  /// Processar cada item recebido do pull remoto e atualizar tabelas Drift.
  ///
  /// A linha local é achada pelo vínculo de ids. Numa atualização, os campos que
  /// o servidor não conhece (umidade, status do talhão...) ficam como estão.
  ///
  /// Um registro com alteração ainda não aceita não é sobrescrito: devolve
  /// false, e ele volta no próximo pull.
  Future<bool> _processPulledItem(Map<String, dynamic> item) async {
    final recebido = (item['entityType'] as String? ?? '').toUpperCase();
    final tipo = recebido == 'INSPECAO' ? 'INSPECAO_FITOSSANITARIA' : recebido;
    final dados = item['data'] as Map<String, dynamic>? ?? {};
    final idRemoto = dados['id'] as int?;
    if (idRemoto == null) return true;
    // No servidor um evento pode não ter talhão; o app não tem onde mostrá-lo.
    if (tipo == 'EVENTO' &&
        dados['talhaoId'] == null &&
        item['operation'] != 'DELETE') {
      return true;
    }

    try {
      return await _db.transaction(() async {
        final idLocal = await _db.idLocalDe(tipo, idRemoto);
        final fila =
            idLocal == null ? <SyncQueueData>[] : await _db.getPendingItems();
        if ((item['operation'] as String? ?? '').toUpperCase() == 'DELETE') {
          if (idLocal != null) {
            await _excluirLocal(tipo, idLocal);
            await _descartarPendentes(tipo, idLocal, fila, {});
          }
          return true;
        }
        if (fila.any((pendente) => _eDoRegistro(pendente, tipo, idLocal!))) {
          return false;
        }
        final idGravado = await _gravarLocal(tipo, idLocal, idRemoto, dados);
        if (idLocal == null && idGravado != null) {
          await _db.vincularIds(tipo, idGravado, idRemoto);
        }
        return true;
      });
    } catch (e) {
      _logger.w('⚠️ Erro ao processar item do pull ($tipo #$idRemoto): $e');
      return false;
    }
  }

  Future<void> _excluirLocal(String tipo, int id) async {
    switch (tipo) {
      case 'FAZENDA':
        await (_db.delete(_db.fazendasLocal)..where((t) => t.id.equals(id)))
            .go();
      case 'TALHAO':
        await (_db.delete(_db.talhoesLocal)..where((t) => t.id.equals(id)))
            .go();
      case 'SAFRA':
        await _db.excluirSafraLocal(id);
      case 'EVENTO':
        await (_db.delete(_db.eventosManejosLocal)
              ..where((t) => t.id.equals(id)))
            .go();
      case 'INSPECAO_FITOSSANITARIA':
        await (_db.delete(_db.inspecoesCampoLocal)
              ..where((t) => t.id.equals(id)))
            .go();
    }
    await _db.desvincularIds(tipo, id);
  }

  /// Atualiza a linha [id] ou, se for null, insere uma nova. Devolve o id local.
  Future<int?> _gravarLocal(
    String tipo,
    int? id,
    int idRemoto,
    Map<String, dynamic> d,
  ) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final criadoEm =
        d['dataInspecao'] as String? ?? d['dataCriacao'] as String? ?? agora;

    Future<int> pai(String tipoPai, String campo) async {
      final remoto = d[campo] as int;
      final local = await _db.idLocalDe(tipoPai, remoto);
      if (local == null) {
        throw StateError('$tipoPai $remoto não está no aparelho');
      }
      return local;
    }

    Future<Value<int?>> safra() async =>
        Value(d['safraId'] == null ? null : await pai('SAFRA', 'safraId'));

    switch (tipo) {
      case 'FAZENDA':
        final produtorId = await _produtorLocal(
            d['produtorId'] as int, d['produtorNome'] as String?);
        // Nulo: o servidor nunca recebeu, então vale a do aparelho.
        // Vazio: alguém apagou.
        final localizacao = d['localizacao'] as String?;
        final linha = FazendasLocalCompanion(
          nome: Value(d['nome'] as String),
          localizacao: localizacao == null
              ? const Value.absent()
              : Value(localizacao.isEmpty ? null : localizacao),
          areaTotal: Value((d['areaTotal'] as num?)?.toDouble()),
          produtorId: Value(produtorId),
          updatedAt: Value(agora),
        );
        if (id == null) {
          return _db
              .into(_db.fazendasLocal)
              .insert(linha.copyWith(createdAt: Value(criadoEm)));
        }
        await (_db.update(_db.fazendasLocal)..where((t) => t.id.equals(id)))
            .write(linha);
        return id;

      case 'TALHAO':
        final linha = TalhoesLocalCompanion(
          fazendaId: Value(await _fazendaDoTalhao(d)),
          nome: Value(d['numero'] as String),
          area: Value((d['area'] as num?)?.toDouble()),
          culturaAtual: Value(d['cultura'] as String?),
          updatedAt: Value(agora),
        );
        if (id == null) {
          return _db.into(_db.talhoesLocal).insert(
                linha.copyWith(
                    status: const Value('ATIVO'), createdAt: Value(criadoEm)),
              );
        }
        await (_db.update(_db.talhoesLocal)..where((t) => t.id.equals(id)))
            .write(linha);
        return id;

      case 'SAFRA':
        final linha = SafrasLocalCompanion(
          talhaoId: Value(await pai('TALHAO', 'talhaoId')),
          cultura: Value(d['cultura'] as String),
          cultivar: Value(d['cultivar'] as String?),
          dataPlantio: Value(d['dataPlantio'] as String),
          areaHa: Value((d['areaHa'] as num).toDouble()),
          encerradaEm: Value(d['encerradaEm'] as String?),
          producaoKg: Value((d['producaoKg'] as num?)?.toDouble()),
          updatedAt: Value(agora),
        );
        if (id == null) {
          return _db
              .into(_db.safrasLocal)
              .insert(linha.copyWith(createdAt: Value(criadoEm)));
        }
        await (_db.update(_db.safrasLocal)..where((t) => t.id.equals(id)))
            .write(linha);
        return id;

      case 'EVENTO':
        final linha = EventosManejosLocalCompanion(
          talhaoId: Value(await pai('TALHAO', 'talhaoId')),
          tipo: Value(
              d['tipo'] == 'APLICACAO' ? 'PULVERIZACAO' : d['tipo'] as String),
          dataEvento: Value(d['data'] as String),
          descricao: Value(d['descricao'] as String?),
          // Null é evento antigo, sem esses dados: mantém o que há no aparelho.
          status: Value.absentIfNull(d['status'] as String?),
          // Vazio é valor apagado.
          responsavel: switch (d['responsavel'] as String?) {
            null => const Value.absent(),
            '' => const Value(null),
            final nome => Value(nome),
          },
          dados: Value.absentIfNull(_dadosDoEvento(d)),
          custo: Value((d['custo'] as num?)?.toDouble()),
          safraId: await safra(),
          updatedAt: Value(agora),
        );
        if (id == null) {
          return _db.into(_db.eventosManejosLocal).insert(
                linha.copyWith(
                  status: Value(d['status'] as String? ?? 'EXECUTADO'),
                  createdAt: Value(criadoEm),
                ),
              );
        }
        await (_db.update(_db.eventosManejosLocal)
              ..where((t) => t.id.equals(id)))
            .write(linha);
        return id;

      case 'INSPECAO_FITOSSANITARIA':
        final linha = InspecoesCampoLocalCompanion(
          idRemote: Value(idRemoto),
          fazendaId: Value(await pai('FAZENDA', 'fazendaId')),
          talhaoId: Value(await pai('TALHAO', 'talhaoId')),
          // O app guarda o estágio sem separador (ENCHIMENTOGRAOS).
          estagioFenologico:
              Value((d['estagioFenologico'] as String).replaceAll('_', '')),
          nivelInfestacao: Value(d['nivelInfestacao'] as String),
          pragas: Value.absentIfNull(d['pragas'] as String?),
          observacoesTecnicas: Value(d['observacoesTecnicas'] as String?),
          recomendacaoManejo: Value(d['recomendacaoManejo'] as String?),
          latitude: Value.absentIfNull(d['latitude'] as String?),
          longitude: Value.absentIfNull(d['longitude'] as String?),
          fotoUrl: Value.absentIfNull(d['fotoUrl'] as String?),
          amostragens: switch (d['amostragens']) {
            final List<dynamic> lista when lista.isNotEmpty =>
              Value(jsonEncode(lista)),
            _ => const Value.absent(),
          },
          safraId: await safra(),
          responsavelNome: Value.absentIfNull(d['responsavelNome'] as String?),
          responsavelCrea: Value(d['responsavelCrea'] as String?),
          statusSync: const Value('SYNCED'),
          updatedAt: Value(agora),
        );
        if (id == null) {
          return _db
              .into(_db.inspecoesCampoLocal)
              .insert(linha.copyWith(createdAt: Value(criadoEm)));
        }
        await (_db.update(_db.inspecoesCampoLocal)
              ..where((t) => t.id.equals(id)))
            .write(linha);
        return id;
    }
    return null;
  }

  /// Quantidade e aplicação no formato da coluna `dados`, ou null se o servidor
  /// não as tem.
  static String? _dadosDoEvento(Map<String, dynamic> d) {
    final partes = [d['quantidadeValor'], d['quantidadeUnidade']].nonNulls;
    final quantidade =
        d['quantidadeInformada'] ?? (partes.isEmpty ? null : partes.join(' '));
    final aplicacao = d['aplicacao'];
    if (quantidade == null && aplicacao == null) return null;
    return jsonEncode({
      if (quantidade != null) 'quantidade': quantidade,
      if (aplicacao != null) 'aplicacao': aplicacao,
    });
  }

  /// Id local do produtor, registrando-o se ainda não existe neste aparelho.
  Future<int> _produtorLocal(int idRemoto, String? nome) async {
    final existente = await _db.idLocalDe('USUARIO', idRemoto);
    if (existente != null) return existente;
    final agora = DateTime.now().toUtc().toIso8601String();
    final id = await _db.into(_db.usuariosLocal).insert(
          UsuariosLocalCompanion.insert(
            // O servidor não informa o e-mail de outras pessoas.
            email: 'servidor:$idRemoto',
            nome: nome ?? 'Produtor #$idRemoto',
            perfil: 'PRODUTOR',
            createdAt: agora,
            updatedAt: agora,
          ),
        );
    await _db.vincularIds('USUARIO', id, idRemoto);
    return id;
  }

  /// O RTV recebe o talhão sem a fazenda; grava ao menos o nome dela.
  Future<int> _fazendaDoTalhao(Map<String, dynamic> talhao) async {
    final idRemoto = talhao['fazendaId'] as int;
    final existente = await _db.idLocalDe('FAZENDA', idRemoto);
    if (existente != null) return existente;
    final agora = DateTime.now().toUtc().toIso8601String();
    final id = await _db.into(_db.fazendasLocal).insert(
          FazendasLocalCompanion.insert(
            nome: talhao['fazendaNome'] as String? ?? 'Fazenda #$idRemoto',
            produtorId: 0, // desconhecido
            createdAt: agora,
            updatedAt: agora,
          ),
        );
    await _db.vincularIds('FAZENDA', id, idRemoto);
    return id;
  }

  /// FINALIZAR LOG DE SINCRONIZAÇÃO
  Future<void> _finalizeSyncLog(
    int syncLogId,
    String status, [
    int total = 0,
    int success = 0,
    int conflicts = 0,
    int errors = 0,
  ]) async {
    await (_db.update(_db.syncLog)..where((tbl) => tbl.id.equals(syncLogId)))
        .write(
      SyncLogCompanion(
        finishedAt: Value(DateTime.now().toUtc().toIso8601String()),
        status: Value(status),
        totalItems: Value(total),
        success: Value(success),
        conflicts: Value(conflicts),
        errors: Value(errors),
      ),
    );
  }

  /// Utilitários
  Map<String, dynamic> _parseJsonPayload(String payload) {
    try {
      return jsonDecode(payload) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }

  Future<void> _updateItemChecksum(int itemId) {
    // TODO: Implementar atualização de checksum
    return Future.value();
  }

  void _emitState(SyncEngineState state) {
    _estado = state;
    if (!_stateController.isClosed) _stateController.add(state);
  }

  void _emitProgress({
    required int current,
    required int total,
    required String currentItemId,
  }) {
    if (_progressController.isClosed) return;
    _progressController.add(
      SyncProgress(
        current: current,
        total: total,
        currentItemId: currentItemId,
      ),
    );
  }

  Future<void> dispose() async {
    await _stateController.close();
    await _progressController.close();
  }
}

// ============================================================================
// MODELOS AUXILIARES
// ============================================================================

enum SyncEngineState {
  idle,
  offline,
  syncing,
  unstableConnection,
  partial,
  conflict,
  error,
  done,
}

class SyncProgress {
  final int current;
  final int total;
  final String currentItemId;

  SyncProgress({
    required this.current,
    required this.total,
    required this.currentItemId,
  });

  double get percentage => (current / total) * 100;
}

class RemoteOperationResult {
  final bool success;
  final int? statusCode;
  final int? remoteId;
  final String? errorMessage;
  final bool isNetworkError;

  RemoteOperationResult({
    required this.success,
    this.statusCode,
    this.remoteId,
    this.errorMessage,
    this.isNetworkError = false,
  });
}

extension SyncQueueDataCompat on SyncQueueData {
  String get localId => entityIdLocal;
  int get localVersion => version;
}
