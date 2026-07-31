import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/features/offline/screens/offline_screen.dart';

/// Wrapper que monitora a conectividade e exibe uma barra informativa
/// quando o dispositivo perde a conexão.
///
/// FILOSOFIA LOCAL-FIRST:
/// O app NÃO é bloqueado quando fica offline. O agrônomo continua
/// navegando normalmente — o Drift (SQLite) garante que todos os dados
/// estão disponíveis localmente. Apenas um aviso discreto (barra) é
/// exibido, com ação opcional para ver o painel de campo.
///
/// Comportamento:
/// 1. Escuta `connectivityStatusProvider` via `ref.listen`
/// 2. Offline → Exibe `_OfflineBannerOverlay` preso ao topo da tela
/// 3. Online → Remove a barra + SnackBar de confirmação de reconexão
/// 4. Barra tem botão "Ver Status" que abre `OfflineScreen` como sheet
class ConnectivityWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const ConnectivityWrapper({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  ConsumerState<ConnectivityWrapper> createState() =>
      _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends ConsumerState<ConnectivityWrapper>
    with SingleTickerProviderStateMixin {
  bool _isOffline = false;
  late AnimationController _bannerController;
  late Animation<double> _bannerAnimation;

  @override
  void initState() {
    super.initState();

    _bannerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _bannerAnimation = CurvedAnimation(
      parent: _bannerController,
      curve: Curves.easeOutCubic,
    );

    // Verifica estado inicial após o primeiro frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final service = ref.read(connectivityServiceProvider);
        if (!service.isOnline) {
          _goOffline();
        }
      } catch (_) {
        // Provider ainda não inicializado — listener cuidará disso
      }
    });
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  void _goOffline() {
    if (!_isOffline && mounted) {
      setState(() => _isOffline = true);
      _bannerController.forward();
    }
  }

  void _goOnline() {
    if (_isOffline && mounted) {
      _bannerController.reverse().then((_) {
        if (mounted) setState(() => _isOffline = false);
      });

      // SnackBar de reconexão
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.cloud_done_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Reconectado! Sincronizando dados...',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              backgroundColor: AppTheme.successGreen,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      });
    }
  }

  void _abrirPainelCampo() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const OfflineScreen(),
        transitionsBuilder: (_, animation, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 320),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escuta mudanças de conectividade — reage sem bloquear o fluxo
    ref.listen<AsyncValue<bool>>(connectivityStatusProvider, (_, next) {
      next.whenData((isOnline) {
        if (!isOnline) {
          _goOffline();
        } else {
          _goOnline();
        }
      });
    });

    return Stack(
      children: [
        // Conteúdo principal — sempre visível, nunca bloqueado
        widget.child,

        // Barra offline — aparece/desaparece com animação
        if (_isOffline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _OfflineBannerOverlay(
              animation: _bannerAnimation,
              onTapVerStatus: _abrirPainelCampo,
            ),
          ),
      ],
    );
  }
}

// ============================================================================
// BARRA OFFLINE ANIMADA — presa ao topo da tela
// ============================================================================

/// Barra informativa que aparece no topo quando o app detecta ausência de
/// conexão. Não bloqueia nenhuma interação com a tela principal.
class _OfflineBannerOverlay extends StatefulWidget {
  final Animation<double> animation;
  final VoidCallback onTapVerStatus;

  const _OfflineBannerOverlay({
    required this.animation,
    required this.onTapVerStatus,
  });

  @override
  State<_OfflineBannerOverlay> createState() => _OfflineBannerOverlayState();
}

class _OfflineBannerOverlayState extends State<_OfflineBannerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, -1),
        end: Offset.zero,
      ).animate(widget.animation),
      child: FadeTransition(
        opacity: widget.animation,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2E1A),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Ícone pulsante
                AnimatedBuilder(
                  animation: _dotController,
                  builder: (_, __) => Opacity(
                    opacity: 0.5 + (_dotController.value * 0.5),
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accentAmber,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.agriculture_rounded,
                  color: AppTheme.accentAmber,
                  size: 18,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Modo Campo — Funcionando Offline',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                      ),
                      Text(
                        'Dados salvos localmente • Sync automático ao conectar',
                        style: TextStyle(
                          color: Color(0xFF9DC89A),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Botão compacto para abrir painel
                GestureDetector(
                  onTap: widget.onTapVerStatus,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accentAmber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.accentAmber.withOpacity(0.4),
                      ),
                    ),
                    child: const Text(
                      'Ver Status',
                      style: TextStyle(
                        color: AppTheme.accentAmber,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
