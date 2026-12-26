import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/api_config.dart';
import '../connectivity/connectivity_providers.dart';
import '../providers/current_user_provider.dart';
import '../providers/database_provider.dart';
import '../services/api_client.dart';
import 'background_sync_service.dart';
import 'engine/sync_engine.dart';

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
  service.initialize();
  return service;
});

/// Situação da sincronização, para mostrar na tela.
final estadoDoSyncProvider = StreamProvider<SyncEngineState>((ref) async* {
  final engine = await ref.watch(syncEngineProvider.future);
  yield* engine.stateStream;
});
