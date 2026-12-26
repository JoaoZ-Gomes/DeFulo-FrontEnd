import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Safras no banco local. Cada mudança entra na fila de sincronização.
class SafraRepository {
  final DeFuloDatabase _db;

  SafraRepository(this._db);

  /// Safras do talhão: a aberta primeiro, depois da mais nova para a mais
  /// antiga.
  Stream<List<SafraLocal>> watchPorTalhao(int talhaoId) =>
      (_db.select(_db.safrasLocal)
            ..where((t) => t.talhaoId.equals(talhaoId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.encerradaEm.isNull()),
              (t) => OrderingTerm.desc(t.dataPlantio),
            ]))
          .watch()
          .map((linhas) => linhas.map(SafraLocal.fromRow).toList());

  /// Emite null se a safra não existe ou foi excluída.
  Stream<SafraLocal?> watchPorId(int id) =>
      (_db.select(_db.safrasLocal)..where((t) => t.id.equals(id)))
          .watchSingleOrNull()
          .map((linha) => linha == null ? null : SafraLocal.fromRow(linha));

  /// Cria ou atualiza. Lança [StateError] se o talhão já tem outra aberta.
  Future<int> salvar(SafraLocal safra) => _db.transaction(() async {
        final agora = DateTime.now().toUtc().toIso8601String();
        if (safra.aberta) {
          final aberta = await _db.safraAbertaDe(safra.talhaoId);
          if (aberta != null && aberta != safra.id) {
            throw StateError('O talhão já tem uma safra aberta.');
          }
          // O servidor faz o mesmo ao receber a safra.
          await (_db.update(_db.talhoesLocal)
                ..where((t) => t.id.equals(safra.talhaoId)))
              .write(TalhoesLocalCompanion(culturaAtual: Value(safra.cultura)));
        }

        final linha = SafrasLocalCompanion(
          talhaoId: Value(safra.talhaoId),
          cultura: Value(safra.cultura),
          cultivar: Value(safra.cultivar),
          dataPlantio: Value(_dia(safra.dataPlantio)!),
          areaHa: Value(safra.areaHa),
          encerradaEm: Value(_dia(safra.encerradaEm)),
          producaoKg: Value(safra.producaoKg),
          updatedAt: Value(agora),
        );
        final int id;
        if (safra.id == null) {
          id = await _db
              .into(_db.safrasLocal)
              .insert(linha.copyWith(createdAt: Value(agora)));
        } else {
          id = safra.id!;
          await (_db.update(_db.safrasLocal)..where((t) => t.id.equals(id)))
              .write(linha);
        }
        // Vai sempre inteira: para o servidor, campo vazio é campo apagado.
        await _enfileirar(safra.id == null ? 'CREATE' : 'UPDATE', {
          safra.id == null ? 'localDbId' : 'id': id,
          'talhaoId': safra.talhaoId,
          'cultura': safra.cultura,
          'cultivar': safra.cultivar,
          'dataPlantio': _dia(safra.dataPlantio),
          'areaHa': safra.areaHa,
          'encerradaEm': _dia(safra.encerradaEm),
          'producaoKg': safra.producaoKg,
        });
        return id;
      });

  /// Exclui a safra. Os eventos e laudos dela ficam no talhão, sem safra.
  Future<void> deletar(int id) => _db.transaction(() async {
        await _db.excluirSafraLocal(id);
        await _enfileirar('DELETE', {'id': id});
      });

  static String? _dia(DateTime? data) =>
      data?.toIso8601String().substring(0, 10);

  Future<void> _enfileirar(String operacao, Map<String, Object?> dados) async {
    final payload = jsonEncode(dados);
    await _db.into(_db.syncQueue).insert(SyncQueueCompanion.insert(
          entityType: 'SAFRA',
          entityIdLocal: const Uuid().v4(),
          operation: operacao,
          payload: payload,
          checksum: sha256.convert(utf8.encode(payload)).toString(),
          originDevice: await _db.getDeviceId(),
          createdAt: DateTime.now().toUtc().toIso8601String(),
        ));
  }
}
