import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/services/auth_service.dart';
import 'core/sync/sync_providers.dart';
import 'shared/widgets/connectivity_wrapper.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/dashboard/screens/dashboard_screen.dart';
import 'features/fazenda/screens/fazendas_screen.dart';
import 'features/talhao/screens/talhoes_screen.dart';
import 'features/evento/screens/eventos_screen.dart';
import 'features/usuario/screens/perfil_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar outros serviços
  // await initializeServices();

  runApp(
    const ProviderScope(
      child: DeFuloApp(),
    ),
  );
}

class DeFuloApp extends ConsumerWidget {
  const DeFuloApp({Key? key}) : super(key: key);

  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Monitorar estado de autenticação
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
      title: 'DeFulo - Gestão de Inteligência Rural',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      home: authState.when(
        loading: () => const _SplashScreen(),
        error: (err, stack) => _ErrorScreen(error: err.toString()),
        data: (user) => user != null
            // Envolver com ConnectivityWrapper para monitorar conexão
            ? ConnectivityWrapper(
                key: ValueKey(user.id),
                child: const MainTabScreen(),
              )
            : const LoginScreen(),
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(
                'assets/images/logo.png',
                width: 120,
                height: 120,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'DeFulo',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Gestão de Inteligência Rural',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String error;

  const _ErrorScreen({Key? key, required this.error}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 24),
              const Text(
                'Erro ao Inicializar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 24),
              Consumer(
                builder: (_, ref, __) => ElevatedButton(
                  onPressed: () => ref.invalidate(authStateProvider),
                  child: const Text('Tentar Novamente'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tela principal com abas
class MainTabScreen extends ConsumerStatefulWidget {
  const MainTabScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends ConsumerState<MainTabScreen> {
  int _selectedIndex = 0;
  late final AppLifecycleListener _cicloDeVida;

  @override
  void initState() {
    super.initState();
    _cicloDeVida = AppLifecycleListener(
      onResume: () => ref.read(sincronizacaoProvider).valueOrNull?.syncNow(),
    );
  }

  @override
  void dispose() {
    _cicloDeVida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mantém a sincronização automática ligada.
    ref.listen(sincronizacaoProvider, (_, __) {});

    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_city_outlined),
            activeIcon: Icon(Icons.location_city),
            label: 'Fazendas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.agriculture_outlined),
            activeIcon: Icon(Icons.agriculture),
            label: 'Talhões',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            activeIcon: Icon(Icons.event),
            label: 'Eventos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return switch (_selectedIndex) {
      0 => const DashboardScreen(),
      1 => const FazendasScreen(),
      2 => const TalhoesScreen(),
      3 => const EventosScreen(),
      4 => const PerfilScreen(),
      _ => const DashboardScreen(),
    };
  }
}
