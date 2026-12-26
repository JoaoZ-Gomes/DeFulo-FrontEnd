import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'schema.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    UsuariosLocal,
    FazendasLocal,
    TalhoesLocal,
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
  static DeFuloDatabase? _instance;

  DeFuloDatabase._private(QueryExecutor e) : super(e);

  /// Banco isolado para testes automatizados.
  DeFuloDatabase.paraTeste(QueryExecutor e) : super(e);

  static Future<DeFuloDatabase> getInstance() async {
    if (_instance != null) return _instance!;

    final dbPath = await _getDatabasePath();
    _instance = DeFuloDatabase._private(
      NativeDatabase.createInBackground(File(dbPath)),
    );
    return _instance!;
  }

  // Fechar a conexão
  static Future<void> closeInstance() async {
    await _instance?.close();
    _instance = null;
  }

  @override
  int get schemaVersion => 3; // v3: Fazenda/Talhão/Evento/Usuário viram entidades reais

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

  /// Contar itens pendentes
  Future<int> countPendingItems() async {
    return (select(syncQueue)
          ..where((tbl) => tbl.status.equals('PENDING')))
        .get()
        .then((list) => list.length);
  }

  /// Limpar fila de sync concluída
  Future<void> clearSuccessfulItems() async {
    await (delete(syncQueue)
          ..where((tbl) => tbl.status.equals('SUCCESS')))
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
    return (update(inspecoesCampoLocal)
          ..where((tbl) => tbl.id.equals(localId)))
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

Future<String> _getDatabasePath() async {
  final dir = await getApplicationDocumentsDirectory();
  return path.join(dir.path, 'defulo_database.db');
}

String _generateDeviceId() {
  // Em produção, gerar UUIDv4 e armazenar permanentemente
  // Por enquanto, usar package uuid
  return 'device_${DateTime.now().millisecondsSinceEpoch}';
}
