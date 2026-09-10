import 'dart:async';
import 'package:logger/logger.dart';
import '../connectivity/connectivity_service.dart';
import 'engine/sync_engine.dart';

/// Serviço responsável pelo gerenciamento de sincronização em segundo plano.
///
/// Monitora o estado da rede e dispara o [SyncEngine] automaticamente
/// sempre que a conexão com a internet for restaurada.
class BackgroundSyncService {
  final SyncEngine _syncEngine;
  final ConnectivityService _connectivityService;
  final Logger _logger = Logger();

  StreamSubscription<bool>? _connectivitySubscription;
  bool _wasOffline = false;

  BackgroundSyncService({
    required SyncEngine syncEngine,
    required ConnectivityService connectivityService,
  })  : _syncEngine = syncEngine,
        _connectivityService = connectivityService;

  /// Inicializa o escutador de conectividade.
  void initialize() {
    _logger.i('🌐 Inicializando BackgroundSyncService...');
    _wasOffline = !_connectivityService.isOnline;

    _connectivitySubscription = _connectivityService.onlineStateStream.listen(
      (isOnline) async {
        _logger.d('📡 Alteração de conectividade detectada: Online = $isOnline');

        if (isOnline && _wasOffline) {
          _logger.i('⚡ Reconexão com a internet detectada! Disparando sincronização automática...');
          _wasOffline = false;
          await _triggerSync();
        } else if (!isOnline) {
          _wasOffline = true;
          _logger.w('🔴 Dispositivo ficou offline');
        }
      },
    );
  }

  /// Dispara manualmente a sincronização (ex: botão "Sincronizar Agora" na UI)
  Future<void> syncNow() async {
    _logger.i('🔄 Sincronização manual solicitada pelo usuário');
    await _triggerSync();
  }

  Future<void> _triggerSync() async {
    if (!_connectivityService.isOnline) {
      _logger.w('⚠️ Sincronização abortada: sem conexão com a internet');
      return;
    }

    try {
      await _syncEngine.startSync();
    } catch (e) {
      _logger.e('❌ Erro ao disparar sincronização em segundo plano', error: e);
    }
  }

  /// Cancela assinaturas e recursos
  void dispose() {
    _connectivitySubscription?.cancel();
    _logger.i('🛑 BackgroundSyncService finalizado');
  }
}
