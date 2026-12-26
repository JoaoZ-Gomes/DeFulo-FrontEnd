import 'dart:async';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/sync/background_sync_service.dart';
import 'package:defulo/core/sync/engine/sync_engine.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

class _Motor extends Fake implements SyncEngine {
  int vezes = 0;
  Completer<void>? espera;

  @override
  Future<SyncEngineState> startSync() async {
    vezes++;
    await espera?.future;
    return SyncEngineState.done;
  }
}

void main() {
  prepararSqlite();

  late DeFuloDatabase db;
  late _Motor motor;
  late ConexaoFalsa conexao;
  late BackgroundSyncService service;

  Future<void> iniciar({required bool online}) async {
    db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    motor = _Motor();
    conexao = ConexaoFalsa(isOnline: online);
    service = BackgroundSyncService(
        syncEngine: motor, connectivityService: conexao, db: db);
    addTearDown(() async {
      service.dispose();
      await db.close();
    });
    await service.initialize();
    await pumpEventQueue();
  }

  Future<void> salvarFazenda() async {
    final agora = DateTime.now();
    await FazendaRepository(db).salvar(FazendaLocal(
        nome: 'Nova',
        areaTotal: 1,
        produtorId: 1,
        createdAt: agora,
        updatedAt: agora));
    await pumpEventQueue();
  }

  test('sincroniza ao abrir e ao salvar algo novo', () async {
    await iniciar(online: true);
    expect(motor.vezes, 1);
    await salvarFazenda();
    expect(motor.vezes, 2);
  });

  test('sem conexão espera; quando ela volta, sincroniza', () async {
    await iniciar(online: false);
    await salvarFazenda();
    expect(await service.syncNow(), SyncEngineState.offline);
    expect(motor.vezes, 0);

    conexao.mudar(true);
    await pumpEventQueue();
    expect(motor.vezes, 1);
  });

  test('o que é salvo durante uma sincronização sai logo em seguida', () async {
    await iniciar(online: true);
    motor.espera = Completer();
    final emCurso = service.syncNow();
    await pumpEventQueue();
    await salvarFazenda();
    expect(motor.vezes, 2);

    motor.espera!.complete();
    await emCurso;
    expect(motor.vezes, 3);
  });
}
