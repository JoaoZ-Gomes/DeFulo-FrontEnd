import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/repository/exclusao_recusada.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

// ============================================================================
// MODELO DE DOMÍNIO — TalhaoLocal
// ============================================================================

/// Modelo local de Talhão
class TalhaoLocal {
  final int? id; // Pode ser null inicialmente (offline)
  final int fazendaId;
  final String nome;
  final double? area;
  final String? culturaAtual;
  final String? status; // 'ATIVO', 'INATIVO', 'PREPARACAO'
  final double? umidadeSolo;
  final double? temperatura;
  final DateTime? dataUltimoEvento;
  final DateTime createdAt;
  final DateTime updatedAt;

  TalhaoLocal({
    this.id,
    required this.fazendaId,
    required this.nome,
    this.area,
    this.culturaAtual,
    this.status,
    this.umidadeSolo,
    this.temperatura,
    this.dataUltimoEvento,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TalhaoLocal.fromRow(TalhoesLocalData row) => TalhaoLocal(
        id: row.id,
        fazendaId: row.fazendaId,
        nome: row.nome,
        area: row.area,
        culturaAtual: row.culturaAtual,
        status: row.status,
        umidadeSolo: row.umidadeSolo,
        temperatura: row.temperatura,
        dataUltimoEvento: row.dataUltimoEvento != null
            ? DateTime.parse(row.dataUltimoEvento!)
            : null,
        createdAt: DateTime.parse(row.createdAt),
        updatedAt: DateTime.parse(row.updatedAt),
      );
}

// ============================================================================
// REPOSITORY — Talhão (Local-First)
// ============================================================================

class TalhaoRepository {
  final DeFuloDatabase _db;
  final Uuid _uuid = const Uuid();

  TalhaoRepository(this._db);

  /// Stream reativo com todos os talhões de uma fazenda.
  Stream<List<TalhaoLocal>> watchPorFazenda(int fazendaId) {
    return (_db.select(_db.talhoesLocal)
          ..where((tbl) => tbl.fazendaId.equals(fazendaId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch()
        .map((rows) => rows.map(TalhaoLocal.fromRow).toList());
  }

  /// Stream reativo com todos os talhões cadastrados (todas as fazendas).
  Stream<List<TalhaoLocal>> watchTodos() {
    return (_db.select(_db.talhoesLocal)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch()
        .map((rows) => rows.map(TalhaoLocal.fromRow).toList());
  }

  /// Acompanha um talhão; emite null se ele não existe ou foi excluído.
  Stream<TalhaoLocal?> watchPorId(int id) =>
      (_db.select(_db.talhoesLocal)..where((tbl) => tbl.id.equals(id)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : TalhaoLocal.fromRow(row));

  /// Salva (cria ou atualiza) um talhão e enfileira para sync em transação.
  Future<int> salvar(TalhaoLocal talhao) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final localUuid = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      int localId;
      String operation;
      Map<String, dynamic> payload;

      if (talhao.id == null) {
        operation = 'CREATE';
        localId = await _db.into(_db.talhoesLocal).insert(
              TalhoesLocalCompanion.insert(
                fazendaId: talhao.fazendaId,
                nome: talhao.nome,
                area: Value(talhao.area),
                culturaAtual: Value(talhao.culturaAtual),
                status: Value(talhao.status ?? 'ATIVO'),
                umidadeSolo: Value(talhao.umidadeSolo),
                temperatura: Value(talhao.temperatura),
                createdAt: agora,
                updatedAt: agora,
              ),
            );

        payload = {
          'localDbId': localId,
          'fazendaId': talhao.fazendaId,
          'numero':
              talhao.nome, // Mapeado no backend como numero/nome do talhão
          'area': talhao.area,
          'cultura': talhao.culturaAtual,
          'createdAt': agora,
        };
      } else {
        operation = 'UPDATE';
        localId = talhao.id!;
        await (_db.update(_db.talhoesLocal)
              ..where((tbl) => tbl.id.equals(localId)))
            .write(
          TalhoesLocalCompanion(
            nome: Value(talhao.nome),
            area: Value(talhao.area),
            culturaAtual: Value(talhao.culturaAtual),
            status: Value(talhao.status),
            umidadeSolo: Value(talhao.umidadeSolo),
            temperatura: Value(talhao.temperatura),
            updatedAt: Value(agora),
          ),
        );

        payload = {
          'id': localId,
          'fazendaId': talhao.fazendaId,
          'numero': talhao.nome,
          'area': talhao.area,
          'cultura': talhao.culturaAtual,
          'updatedAt': agora,
        };
      }

      final payloadJson = jsonEncode(payload);
      final checksum = sha256.convert(utf8.encode(payloadJson)).toString();

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('TALHAO'),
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

  /// Remove um talhão e enfileira DELETE no sync.
  ///
  /// Lança [ExclusaoRecusada] se ele ainda tem eventos, laudos ou safras.
  Future<void> deletar(int id) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final localUuid = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      final eventos = await (_db.select(_db.eventosManejosLocal)
            ..where((tbl) => tbl.talhaoId.equals(id)))
          .get();
      if (eventos.isNotEmpty) {
        throw const ExclusaoRecusada(
            'Este talhão ainda tem eventos. Exclua os eventos primeiro.');
      }
      final laudos = await (_db.select(_db.inspecoesCampoLocal)
            ..where((tbl) => tbl.talhaoId.equals(id)))
          .get();
      if (laudos.isNotEmpty) {
        throw const ExclusaoRecusada(
            'Este talhão tem laudos de inspeção e não pode ser excluído.');
      }
      final safras = await (_db.select(_db.safrasLocal)
            ..where((tbl) => tbl.talhaoId.equals(id)))
          .get();
      if (safras.isNotEmpty) {
        throw const ExclusaoRecusada(
            'Este talhão tem safras. Exclua as safras primeiro.');
      }
      await (_db.delete(_db.talhoesLocal)..where((tbl) => tbl.id.equals(id)))
          .go();

      final payloadJson = jsonEncode({'id': id});
      final checksum = sha256.convert(utf8.encode(payloadJson)).toString();

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('TALHAO'),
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
