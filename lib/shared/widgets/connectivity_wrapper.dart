import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/widgets/faixa_offline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mostra a [FaixaOffline] acima de [child] enquanto não há conexão e avisa
/// quando ela volta. O app continua utilizável o tempo todo.
class ConnectivityWrapper extends ConsumerWidget {
  final Widget child;

  const ConnectivityWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(connectivityStatusProvider, (antes, agora) {
      if (antes?.valueOrNull == false && agora.valueOrNull == true) {
        mostrarAviso(context, 'Conexão restabelecida. Sincronizando os dados.');
      }
    });
    final offline = ref.watch(connectivityStatusProvider).valueOrNull == false;

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: offline
              ? const FaixaOffline()
              : const SizedBox(width: double.infinity),
        ),
        Expanded(
          // A faixa já ocupa o espaço da barra de status.
          child: MediaQuery.removePadding(
            context: context,
            removeTop: offline,
            child: child,
          ),
        ),
      ],
    );
  }
}
