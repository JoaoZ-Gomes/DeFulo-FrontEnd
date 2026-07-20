import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'connectivity_service.dart';

/// Provider base para o Dio (cliente HTTP)
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));
});

/// Provider para a instância do ConnectivityService.
/// 
/// Ele mesmo gerencia a criação, inicialização e limpeza (dispose)
/// garantindo que não haverá memory leaks das streams.
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final dio = ref.watch(dioProvider);
  
  final service = ConnectivityService(
    dio: dio,
    // TODO: Substituir pela URL real do backend em produção
    baseUrl: 'http://localhost:8080',
  );

  // Inicializa o serviço (dispara o listener interno)
  service.initialize();

  // Garante o encerramento do serviço quando o provider for destruído
  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// StreamProvider que emite `true` (online) ou `false` (offline)
/// a cada mudança de conectividade detectada pelo ConnectivityService.
/// 
/// Uso nas telas:
/// ```dart
/// final isOnline = ref.watch(connectivityStatusProvider);
/// isOnline.when(
///   data: (online) => online ? Text('Online') : Text('Offline'),
///   loading: () => CircularProgressIndicator(),
///   error: (e, s) => Text('Erro'),
/// );
/// ```
final connectivityStatusProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onlineStateStream;
});

/// StreamProvider que emite a latência em milissegundos
/// a cada verificação de qualidade de conexão.
final connectivityLatencyProvider = StreamProvider<int>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.latencyStream;
});
