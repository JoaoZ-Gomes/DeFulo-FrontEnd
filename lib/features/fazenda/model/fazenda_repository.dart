import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/repository/exclusao_recusada.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

// ============================================================================
// MODELO DE DOMÍNIO — FazendaLocal
// ============================================================================

/// Modelo local de Fazenda.
class FazendaLocal {
  final int? id; // Null antes do primeiro save
  final String nome;
  final String? localizacao;
  final double? latitude;
  final double? longitude;
  final double? areaTotal;
  final int produtorId;

  /// Nome do produtor — denormalizado via join com `usuarios_local` apenas
  /// para exibição na UI (não é persistido nesta tabela).
  final String? produtorNome;
  final DateTime createdAt;
  final DateTime updatedAt;

  FazendaLocal({
    this.id,
    required this.nome,
    this.localizacao,
    this.latitude,
    this.longitude,
    this.areaTotal,
    required this.produtorId,
    this.produtorNome,
    required this.createdAt,
    required this.updatedAt,
  });

  FazendaLocal copyWith({
    int? id,
    String? nome,
    String? localizacao,
    double? latitude,
    double? longitude,
    double? areaTotal,
    int? produtorId,
    String? produtorNome,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FazendaLocal(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      localizacao: localizacao ?? this.localizacao,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      areaTotal: areaTotal ?? this.areaTotal,
      produtorId: produtorId ?? this.produtorId,
      produtorNome: produtorNome ?? this.produtorNome,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory FazendaLocal.fromRow(FazendasLocalData row, {String? produtorNome}) {
    return FazendaLocal(
      id: row.id,
      nome: row.nome,
      localizacao: row.localizacao,
      latitude: row.latitude,
      longitude: row.longitude,
      areaTotal: row.areaTotal,
      produtorId: row.produtorId,
      produtorNome: produtorNome,
      createdAt: DateTime.parse(row.createdAt),
      updatedAt: DateTime.parse(row.updatedAt),
    );
  }
}

// ============================================================================
// REPOSITORY — Fazenda (Local-First)
// ============================================================================

/// Repositório responsável pela persistência local das fazendas.
///
/// Segue o mesmo padrão local-first: toda escrita acontece primeiro no
/// SQLite (Drift) e enfileira na SyncQueue em transação.
class FazendaRepository {
  final DeFuloDatabase _db;
  final Uuid _uuid = const Uuid();

  FazendaRepository(this._db);

  /// Stream reativo com todas as fazendas, já com o nome do produtor
  /// resolvido via join — a UI se atualiza sozinha a cada alteração.
  Stream<List<FazendaLocal>> watchTodas() {
    final query = _db.select(_db.fazendasLocal).join([
      leftOuterJoin(
        _db.usuariosLocal,
        _db.usuariosLocal.id.equalsExp(_db.fazendasLocal.produtorId),
      ),
    ])
      ..orderBy([OrderingTerm.desc(_db.fazendasLocal.createdAt)]);

    return query.watch().map((rows) => rows
        .map((row) => FazendaLocal.fromRow(
              row.readTable(_db.fazendasLocal),
              produtorNome: row.readTableOrNull(_db.usuariosLocal)?.nome,
            ))
        .toList());
  }

  /// Acompanha uma fazenda; emite null se ela não existe ou foi excluída.
  Stream<FazendaLocal?> watchPorId(int id) {
    final query = _db.select(_db.fazendasLocal).join([
      leftOuterJoin(
        _db.usuariosLocal,
        _db.usuariosLocal.id.equalsExp(_db.fazendasLocal.produtorId),
      ),
    ])
      ..where(_db.fazendasLocal.id.equals(id));

    return query.watchSingleOrNull().map((row) => row == null
        ? null
        : FazendaLocal.fromRow(
            row.readTable(_db.fazendasLocal),
            produtorNome: row.readTableOrNull(_db.usuariosLocal)?.nome,
          ));
  }

  /// Salva (cria ou atualiza) uma fazenda no banco local e enfileira para sync.
  Future<int> salvar(FazendaLocal fazenda) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final localUuid = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      int localId;
      String operation;
      Map<String, dynamic> payload;

      if (fazenda.id == null) {
        operation = 'CREATE';
        localId = await _db.into(_db.fazendasLocal).insert(
              FazendasLocalCompanion.insert(
                nome: fazenda.nome,
                localizacao: Value(fazenda.localizacao),
                latitude: Value(fazenda.latitude),
                longitude: Value(fazenda.longitude),
                areaTotal: Value(fazenda.areaTotal),
                produtorId: fazenda.produtorId,
                createdAt: agora,
                updatedAt: agora,
              ),
            );

        payload = {
          'localDbId': localId,
          'nome': fazenda.nome,
          'localizacao': fazenda.localizacao,
          'latitude': fazenda.latitude,
          'longitude': fazenda.longitude,
          'areaTotal': fazenda.areaTotal,
          'produtorId': fazenda.produtorId,
          'createdAt': agora,
        };
      } else {
        operation = 'UPDATE';
        localId = fazenda.id!;
        await (_db.update(_db.fazendasLocal)
              ..where((tbl) => tbl.id.equals(localId)))
            .write(
          FazendasLocalCompanion(
            nome: Value(fazenda.nome),
            localizacao: Value(fazenda.localizacao),
            latitude: Value(fazenda.latitude),
            longitude: Value(fazenda.longitude),
            areaTotal: Value(fazenda.areaTotal),
            updatedAt: Value(agora),
          ),
        );

        payload = {
          'id': localId,
          'nome': fazenda.nome,
          // Vazio apaga no servidor; nulo seria ignorado.
          'localizacao': fazenda.localizacao ?? '',
          'latitude': fazenda.latitude,
          'longitude': fazenda.longitude,
          'areaTotal': fazenda.areaTotal,
          'produtorId': fazenda.produtorId,
          'updatedAt': agora,
        };
      }

      final payloadJson = jsonEncode(payload);
      final checksum = sha256.convert(utf8.encode(payloadJson)).toString();

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('FAZENDA'),
              entityIdLocal: Value(localUuid),
              operation: Value(operation),
              payload: Value(payloadJson),
              status: const Value('PENDING'),
              checksum: Value(checksum),
              originDevice: Value(deviceId),
              createdAt: Value(agora),
            ),
          );

      return localId;
    });
  }

  /// Remove uma fazenda e enfileira DELETE no sync.
  ///
  /// Lança [ExclusaoRecusada] se ela ainda tem talhões.
  Future<void> deletar(int id) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final localUuid = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      final talhoes = await (_db.select(_db.talhoesLocal)
            ..where((tbl) => tbl.fazendaId.equals(id)))
          .get();
      if (talhoes.isNotEmpty) {
        throw const ExclusaoRecusada(
            'Esta fazenda ainda tem talhões. Exclua os talhões primeiro.');
      }
      await (_db.delete(_db.fazendasLocal)..where((tbl) => tbl.id.equals(id)))
          .go();

      final payloadJson = jsonEncode({'id': id});
      final checksum = sha256.convert(utf8.encode(payloadJson)).toString();

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('FAZENDA'),
              entityIdLocal: Value(localUuid),
              operation: const Value('DELETE'),
              payload: Value(payloadJson),
              status: const Value('PENDING'),
              checksum: Value(checksum),
              originDevice: Value(deviceId),
              createdAt: Value(agora),
            ),
          );
    });
  }
}
