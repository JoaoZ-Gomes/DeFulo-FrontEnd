import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/offline/screens/offline_screen.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Situação da conexão na barra do topo. Abre o Status do Campo.
class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icone, cor, situacao) =
        switch (ref.watch(connectivityStatusProvider)) {
      AsyncData(value: true) => (
          Icons.wifi_rounded,
          AppMarca.sobreMarca,
          'Conectado'
        ),
      AsyncLoading() => (
          Icons.sync_rounded,
          AppMarca.sobreMarcaSuave,
          'Verificando conexão'
        ),
      _ => (Icons.wifi_off_rounded, AppMarca.ambar, 'Sem conexão'),
    };

    return IconButton(
      icon: Icon(icone, color: cor),
      tooltip: '$situacao. Ver Status do Campo',
      onPressed: () => context.abrir(const OfflineScreen()),
    );
  }
}
