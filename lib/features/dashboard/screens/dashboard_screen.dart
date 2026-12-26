import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/dashboard/widgets/cartao_de_sincronizacao.dart';
import 'package:defulo/features/dashboard/widgets/eventos_recentes.dart';
import 'package:defulo/features/dashboard/widgets/fazendas_recentes.dart';
import 'package:defulo/features/dashboard/widgets/resumo_do_painel.dart';
import 'package:defulo/features/inspecao/screens/laudos_list_screen.dart';
import 'package:defulo/features/usuario/screens/perfil_screen.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/connectivity_banner.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/item_de_navegacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Painel inicial: sincronização, totais e registros recentes.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nome = ref.watch(authStateProvider).valueOrNull?.nome.trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('DeFulo'),
        actions: [
          const ConnectivityBanner(),
          IconButton(
            icon: const Icon(Icons.person_outlined),
            tooltip: 'Abrir perfil',
            onPressed: () => context.abrir(const PerfilScreen()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => sincronizarAgora(context, ref),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppEspacos.md),
          child: ConteudoLimitado(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    nome.isEmpty ? 'Olá!' : 'Olá, ${nome.split(' ').first}!',
                    style: context.textos.headlineSmall,
                  ),
                ),
                Text(
                  'Hoje é ${Formatos.diaPorExtenso(DateTime.now())}',
                  style: context.textos.bodyMedium!
                      .copyWith(color: context.cores.textoSuave),
                ),
                const SizedBox(height: AppEspacos.lg),
                const CartaoDeSincronizacao(),
                const SizedBox(height: AppEspacos.sm),
                const ResumoDoPainel(),
                const SizedBox(height: AppEspacos.sm),
                ItemDeNavegacao(
                  icone: Icons.menu_book_rounded,
                  titulo: 'Caderno de Campo',
                  detalhe: 'Laudos de inspeção fitossanitária',
                  aoTocar: () => context.abrir(const LaudosListScreen()),
                ),
                const SizedBox(height: AppEspacos.lg),
                const FazendasRecentes(),
                const SizedBox(height: AppEspacos.lg),
                const EventosRecentes(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
