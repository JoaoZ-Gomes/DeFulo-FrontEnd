import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/api_config.dart';
import '../services/api_client.dart';
import 'connectivity_service.dart';

/// Instância única do ConnectivityService; se encerra com o provider.
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService(
    dio: ref.watch(dioProvider),
    baseUrl: apiBaseUrl,
  );
  service.initialize();
  ref.onDispose(service.dispose);
  return service;
});

/// `true` quando o servidor responde. Emite o resultado da primeira
/// verificação e depois cada mudança.
final connectivityStatusProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);
  await service.pronto;
  yield service.isOnline;
  yield* service.onlineStateStream;
});
