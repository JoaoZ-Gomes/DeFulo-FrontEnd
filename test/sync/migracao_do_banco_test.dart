import 'dart:io';

import 'package:defulo/core/database/database.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

void main() {
  prepararSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('aparelho com o banco v3 mantém os laudos e baixa tudo de novo',
      () async {
    final pasta = Directory.systemTemp.createTempSync('defulo_banco');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final arquivo = File('${pasta.path}/banco.db');

    var db = DeFuloDatabase.paraTeste(NativeDatabase(arquivo));
    await db.into(db.inspecoesCampoLocal).insert(
          InspecoesCampoLocalCompanion.insert(
            fazendaId: 1,
            talhaoId: 1,
            estagioFenologico: 'VEGETATIVO',
            nivelInfestacao: 'BAIXO',
            createdAt: '2026-01-01',
            updatedAt: '2026-01-01',
          ),
        );
    await db.update(db.syncMetadata).write(
        const SyncMetadataCompanion(value: Value('2026-12-01T00:00:00Z')));
    // Volta o arquivo ao formato da v3.
    for (final coluna in [
      'foto_url',
      'responsavel_nome',
      'responsavel_crea',
      'amostragens',
    ]) {
      await db.customStatement(
          'ALTER TABLE inspecoes_campo_local DROP COLUMN $coluna');
    }
    await db.customStatement(
        'ALTER TABLE inspecoes_campo_local DROP COLUMN safra_id');
    for (final coluna in ['custo', 'safra_id']) {
      await db.customStatement(
          'ALTER TABLE eventos_manejos_local DROP COLUMN $coluna');
    }
    await db.customStatement('DROP TABLE safras_local');
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    db = DeFuloDatabase.paraTeste(NativeDatabase(arquivo));
    addTearDown(db.close);
    final laudo = (await db.select(db.inspecoesCampoLocal).get()).single;
    expect(laudo.nivelInfestacao, 'BAIXO');
    expect(laudo.fotoUrl, isNull);
    expect(await db.select(db.safrasLocal).get(), isEmpty);
    expect(await db.select(db.eventosManejosLocal).get(), isEmpty);
    final sync = await (db.select(db.syncMetadata)
          ..where((t) => t.key.equals('last_sync_timestamp')))
        .getSingle();
    expect(sync.value, startsWith('1970'));
  });
}
