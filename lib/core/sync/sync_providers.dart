import 'dart:async';

import 'package:defulo/core/config/api_config.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/providers/current_user_provider.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/sync/background_sync_service.dart';
import 'package:defulo/core/sync/engine/sync_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final syncEngineProvider = FutureProvider<SyncEngine>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  // As fazendas são enviadas com o id do produtor no servidor: o vínculo vem antes.
  await ref.watch(currentUsuarioLocalIdProvider.future);
  final engine = SyncEngine(
    db: db,
    dio: ref.watch(dioProvider),
    connectivityService: ref.watch(connectivityServiceProvider),
    baseUrl: apiBaseUrl,
  );
  ref.onDispose(engine.dispose);
  return engine;
});

/// Sincronização automática da pessoa conectada. Funciona enquanto alguém
/// observa este provider (a tela principal).
final sincronizacaoProvider =
    FutureProvider<BackgroundSyncService>((ref) async {
  final service = BackgroundSyncService(
    syncEngine: await ref.watch(syncEngineProvider.future),
    connectivityService: ref.watch(connectivityServiceProvider),
    db: await ref.watch(deFuloDatabaseProvider.future),
  );
  ref.onDispose(service.dispose);
  unawaited(service.initialize());
  return service;
});

/// Situação da sincronização, para mostrar na tela.
final estadoDoSyncProvider = StreamProvider<SyncEngineState>((ref) async* {
  final engine = await ref.watch(syncEngineProvider.future);
  yield* engine.stateStream;
});
