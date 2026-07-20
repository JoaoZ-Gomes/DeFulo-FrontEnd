import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/features/offline/screens/offline_screen.dart';

/// Wrapper que monitora a conectividade e redireciona para a tela offline
/// automaticamente quando o dispositivo perde a conexão.
/// 
/// Uso: Envolver o conteúdo principal do app (ex: MainTabScreen).
/// ```dart
/// ConnectivityWrapper(
///   child: MainTabScreen(),
/// )
/// ```
/// 
/// Comportamento:
/// 1. Escuta `connectivityStatusProvider` via `ref.listen`
/// 2. Offline → Push `OfflineScreen` (fullscreen, não pode dar pop manual)
/// 3. Online → Pop automático + SnackBar "Conexão restabelecida!"
/// 4. Flag `_isShowingOffline` evita múltiplos pushes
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

class _ConnectivityWrapperState extends ConsumerState<ConnectivityWrapper> {
  /// Controla se a tela offline está sendo exibida no momento
  bool _isShowingOffline = false;
  /// Lock para evitar race conditions em transições rápidas
  bool _isTransitioning = false;

  @override
  void initState() {
    super.initState();

    // Verificar estado inicial após o primeiro frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialState();
    });
  }

  /// Verifica o estado de conectividade na inicialização
  void _checkInitialState() {
    try {
      final service = ref.read(connectivityServiceProvider);
      if (!service.isOnline && !_isShowingOffline) {
        _navigateToOffline();
      }
    } catch (e) {
      // Provider ainda não inicializado, será tratado pelo listener
    }
  }

  /// Navega para a tela offline com animação suave
  Future<void> _navigateToOffline() async {
    if (_isShowingOffline || _isTransitioning || !mounted) return;

    _isShowingOffline = true;
    _isTransitioning = true;

    await Navigator.of(context).push(
      PageRouteBuilder(
        opaque: true,
        pageBuilder: (context, animation, secondaryAnimation) {
          return const OfflineScreen();
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
        reverseTransitionDuration: const Duration(milliseconds: 250),
      ),
    );
    
    if (mounted) {
      _isTransitioning = false;
    }
  }

  /// Retorna da tela offline com SnackBar de confirmação
  Future<void> _navigateBackFromOffline() async {
    if (!_isShowingOffline || _isTransitioning || !mounted) return;

    _isShowingOffline = false;
    _isTransitioning = true;

    // Pop seguro da OfflineScreen
    await Navigator.maybePop(context);

    if (mounted) {
      _isTransitioning = false;
      // Mostrar SnackBar de forma segura
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.wifi_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text(
                'Conexão restabelecida! Sincronizando dados...',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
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
  }

  @override
  Widget build(BuildContext context) {
    // Escuta mudanças reativas de conectividade
    ref.listen<AsyncValue<bool>>(connectivityStatusProvider, (previous, next) {
      next.whenData((isOnline) {
        if (!isOnline && !_isShowingOffline) {
          // Perdeu conexão → navegar para offline
          _navigateToOffline();
        } else if (isOnline && _isShowingOffline) {
          // Recuperou conexão → voltar para tela anterior
          _navigateBackFromOffline();
        }
      });
    });

    return widget.child;
  }
}
