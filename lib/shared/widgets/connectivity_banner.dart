import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/features/offline/screens/offline_screen.dart';

/// Widget compacto que exibe o status de conectividade.
/// 
/// Pode ser usado como:
/// - Um item no `actions` da AppBar
/// - Um widget no topo de qualquer tela
/// 
/// Exemplo de uso na AppBar:
/// ```dart
/// AppBar(
///   title: Text('DeFulo'),
///   actions: [
///     const ConnectivityBanner(),
///   ],
/// )
/// ```
class ConnectivityBanner extends ConsumerWidget {
  /// Se true, mostra apenas o ícone (para uso em AppBar actions)
  final bool compactMode;

  const ConnectivityBanner({
    Key? key,
    this.compactMode = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityAsync = ref.watch(connectivityStatusProvider);

    return connectivityAsync.when(
      data: (isOnline) => _buildIndicator(context, isOnline),
      loading: () => _buildIndicator(context, null),
      error: (_, __) => _buildIndicator(context, false),
    );
  }

  Widget _buildIndicator(BuildContext context, bool? isOnline) {
    final Color color;
    final IconData icon;
    final String tooltip;

    if (isOnline == null) {
      color = AppTheme.accentAmber;
      icon = Icons.sync_rounded;
      tooltip = 'Verificando conexão...';
    } else if (isOnline) {
      color = AppTheme.successGreen;
      icon = Icons.wifi_rounded;
      tooltip = 'Online';
    } else {
      color = AppTheme.alertRed;
      icon = Icons.wifi_off_rounded;
      tooltip = 'Offline';
    }

    if (compactMode) {
      return Tooltip(
        message: tooltip,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 18,
              color: color,
            ),
          ),
        ),
      );
    }

    // Modo expandido (banner completo)
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            tooltip,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Banner offline expandido para uso no topo de telas (abaixo da AppBar).
///
/// Mostra-se automaticamente quando offline, se esconde quando online.
/// Clicável — abre o painel de campo (OfflineScreen) como referência rápida.
class OfflineTopBanner extends ConsumerWidget {
  const OfflineTopBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivityAsync = ref.watch(connectivityStatusProvider);

    return connectivityAsync.when(
      data: (isOnline) {
        if (isOnline) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OfflineScreen()),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            color: const Color(0xFF1A2E1A),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.agriculture_rounded,
                  size: 15,
                  color: AppTheme.accentAmber,
                ),
                SizedBox(width: 7),
                Text(
                  'Modo Campo Offline — Toque para ver status',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF9DC89A),
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 11,
                  color: AppTheme.accentAmber,
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
