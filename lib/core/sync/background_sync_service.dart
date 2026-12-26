import 'dart:async';

import 'package:defulo/core/connectivity/connectivity_service.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/sync/engine/sync_engine.dart';

/// Decide quando sincronizar enquanto o app está aberto: ao abrir, ao voltar a
/// conexão, ao salvar algo novo e a cada cinco minutos.
class BackgroundSyncService {
  static const _intervalo = Duration(minutes: 5);

  final SyncEngine _engine;
  final ConnectivityService _conectividade;
  final DeFuloDatabase _db;

  final _assinaturas = <StreamSubscription<Object?>>[];
  Timer? _timer;
  Future<SyncEngineState>? _emAndamento;
  bool _repetir = false;
  bool _encerrado = false;

  BackgroundSyncService({
    required SyncEngine syncEngine,
    required ConnectivityService connectivityService,
    required DeFuloDatabase db,
  })  : _engine = syncEngine,
        _conectividade = connectivityService,
        _db = db;

  Future<void> initialize() async {
    _timer = Timer.periodic(_intervalo, (_) => syncNow());
    await _conectividade.pronto;
    if (_encerrado) return;

    _assinaturas.add(_conectividade.onlineStateStream.listen((online) {
      if (online) _sincronizar();
    }));

    int? anterior;
    _assinaturas.add(_db.watchPendentes().listen((total) {
      final temNovo = anterior != null && total > anterior!;
      anterior = total;
      // Salvo durante uma sincronização: ela já leu a fila, então roda de novo.
      if (temNovo && _conectividade.isOnline) _sincronizar(repetir: true);
    }));

    if (_conectividade.isOnline) await _sincronizar();
  }

  /// Verifica a conexão e sincroniza. Devolve como terminou.
  Future<SyncEngineState> syncNow() async {
    await _conectividade.verificar();
    if (_encerrado || !_conectividade.isOnline) return SyncEngineState.offline;
    return _sincronizar();
  }

  Future<SyncEngineState> _sincronizar({bool repetir = false}) {
    if (_emAndamento != null) {
      _repetir = _repetir || repetir;
      return _emAndamento!;
    }
    return _emAndamento = _rodar().whenComplete(() => _emAndamento = null);
  }

  Future<SyncEngineState> _rodar() async {
    SyncEngineState resultado;
    do {
      _repetir = false;
      resultado = await _engine.startSync();
    } while (_repetir && !_encerrado && resultado != SyncEngineState.offline);
    return resultado;
  }

  void dispose() {
    _encerrado = true;
    _timer?.cancel();
    for (final assinatura in _assinaturas) {
      assinatura.cancel();
    }
  }
}
