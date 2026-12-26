import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/theme/tema_provider.dart';
import 'package:defulo/features/auth/screens/login_screen.dart';
import 'package:defulo/features/inicio/screens/abertura_screen.dart';
import 'package:defulo/features/inicio/screens/main_tab_screen.dart';
import 'package:defulo/shared/widgets/connectivity_wrapper.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Raiz do app: tema, idioma e a escolha entre login e painel.
class DeFuloApp extends ConsumerWidget {
  const DeFuloApp({super.key});

  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    // Ao entrar ou sair, fecha as telas abertas por cima da inicial.
    ref.listen(authStateProvider, (antes, agora) {
      final de = antes?.valueOrNull;
      final para = agora.valueOrNull;
      final entrouDeNovo =
          (de?.sessaoExpirada ?? false) && !(para?.sessaoExpirada ?? true);
      if (de?.id != para?.id || entrouDeNovo) {
        _navigatorKey.currentState?.popUntil((rota) => rota.isFirst);
      }
    });

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'DeFulo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(temaProvider),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: authState.when(
        loading: () => const AberturaScreen(),
        error: (_, __) => Scaffold(
          body: ErrorState(
            message: 'Não foi possível abrir o app.',
            onRetry: () => ref.invalidate(authStateProvider),
          ),
        ),
        data: (user) => user == null
            ? const LoginScreen()
            : ConnectivityWrapper(
                key: ValueKey(user.id),
                child: const MainTabScreen(),
              ),
      ),
    );
  }
}
