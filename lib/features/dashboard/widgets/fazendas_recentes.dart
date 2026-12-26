import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/fazenda/screens/fazenda_detail_screen.dart';
import 'package:defulo/features/fazenda/screens/fazendas_screen.dart';
import 'package:defulo/features/fazenda/screens/nova_fazenda_screen.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/item_de_navegacao.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// As três fazendas mais recentes.
class FazendasRecentes extends ConsumerWidget {
  const FazendasRecentes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final podeCadastrar =
        ref.watch(authStateProvider).valueOrNull?.podeCadastrarFazenda ?? false;

    return Column(
      children: [
        TituloDeSecao(
          'Suas Fazendas',
          acao: TextButton(
            onPressed: () => context.abrir(const FazendasScreen()),
            child: const Text('Ver todas'),
          ),
        ),
        ref.watch(todasFazendasProvider).when(
              loading: () => const LoadingState(),
              error: (_, __) => ErrorState(
                message: 'Não foi possível carregar as fazendas.',
                onRetry: () => ref.invalidate(todasFazendasProvider),
              ),
              data: (fazendas) => fazendas.isEmpty
                  ? EmptyState(
                      icon: Icons.location_city_outlined,
                      title: 'Nenhuma fazenda ainda',
                      message: podeCadastrar
                          ? 'Cadastre sua primeira fazenda para começar.'
                          : 'As fazendas a que você tem acesso aparecem aqui.',
                      actionLabel: 'Nova Fazenda',
                      onAction: podeCadastrar
                          ? () => context.abrir(const NovaFazendaScreen())
                          : null,
                    )
                  : Column(
                      children: [
                        for (final fazenda in fazendas.take(3))
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppEspacos.xs),
                            child: ItemDeNavegacao(
                              icone: Icons.location_city,
                              titulo: fazenda.nome,
                              detalhe: [
                                fazenda.localizacao ?? 'Local não informado',
                                if (fazenda.areaTotal != null)
                                  Formatos.hectares(fazenda.areaTotal),
                              ].join(' · '),
                              aoTocar: () => context.abrir(
                                  FazendaDetailScreen(fazendaId: fazenda.id!)),
                            ),
                          ),
                      ],
                    ),
            ),
      ],
    );
  }
}
