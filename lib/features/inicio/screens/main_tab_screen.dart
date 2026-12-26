import 'package:defulo/core/sync/sync_providers.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/dashboard/screens/dashboard_screen.dart';
import 'package:defulo/features/evento/screens/eventos_screen.dart';
import 'package:defulo/features/fazenda/screens/fazendas_screen.dart';
import 'package:defulo/features/talhao/screens/talhoes_screen.dart';
import 'package:defulo/features/usuario/screens/perfil_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tela principal com abas: embaixo no celular, na lateral em telas largas.
class MainTabScreen extends ConsumerStatefulWidget {
  const MainTabScreen({super.key});

  @override
  ConsumerState<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends ConsumerState<MainTabScreen> {
  static const _abas = [
    ('Início', Icons.home_outlined, Icons.home),
    ('Fazendas', Icons.location_city_outlined, Icons.location_city),
    ('Talhões', Icons.agriculture_outlined, Icons.agriculture),
    ('Eventos', Icons.event_outlined, Icons.event),
    ('Perfil', Icons.person_outlined, Icons.person),
  ];

  int _aba = 0;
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

  void _trocarAba(final int aba) => setState(() => _aba = aba);

  @override
  Widget build(BuildContext context) {
    // Mantém a sincronização automática ligada.
    ref.listen(sincronizacaoProvider, (_, __) {});

    final lateral =
        MediaQuery.sizeOf(context).width >= AppLarguras.navegacaoLateral;
    final conteudo = switch (_aba) {
      1 => const FazendasScreen(),
      2 => const TalhoesScreen(),
      3 => const EventosScreen(),
      4 => const PerfilScreen(),
      _ => const DashboardScreen(),
    };

    return Scaffold(
      body: Row(
        children: [
          if (lateral) ...[
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: _aba,
                onDestinationSelected: _trocarAba,
                labelType: NavigationRailLabelType.all,
                scrollable: true,
                destinations: [
                  for (final (nome, icone, ativo) in _abas)
                    NavigationRailDestination(
                      icon: Icon(icone),
                      selectedIcon: Icon(ativo),
                      label: Text(nome),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(key: const ValueKey('conteudo'), child: conteudo),
        ],
      ),
      bottomNavigationBar: lateral
          ? null
          : BottomNavigationBar(
              currentIndex: _aba,
              onTap: _trocarAba,
              items: [
                for (final (nome, icone, ativo) in _abas)
                  BottomNavigationBarItem(
                    icon: Icon(icone),
                    activeIcon: Icon(ativo),
                    label: nome,
                  ),
              ],
            ),
    );
  }
}
