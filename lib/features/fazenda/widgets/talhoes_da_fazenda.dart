import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/features/talhao/screens/novo_talhao_screen.dart';
import 'package:defulo/features/talhao/screens/talhao_detail_screen.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/item_de_navegacao.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Talhões da [fazenda], no detalhe dela.
class TalhoesDaFazenda extends ConsumerWidget {
  final FazendaLocal fazenda;
  final bool podeCadastrar;

  const TalhoesDaFazenda({
    super.key,
    required this.fazenda,
    required this.podeCadastrar,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final talhoesProvider = talhoesPorFazendaProvider(fazenda.id!);
    void novoTalhao() => context.abrir(NovoTalhaoScreen(fazenda: fazenda));

    return Column(
      children: [
        TituloDeSecao(
          'Talhões da Fazenda',
          acao: podeCadastrar
              ? TextButton.icon(
                  onPressed: novoTalhao,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Novo'),
                )
              : null,
        ),
        ref.watch(talhoesProvider).when(
              loading: () => const LoadingState(),
              error: (_, __) => ErrorState(
                message: 'Não foi possível carregar os talhões.',
                onRetry: () => ref.invalidate(talhoesProvider),
              ),
              data: (talhoes) => talhoes.isEmpty
                  ? EmptyState(
                      icon: Icons.grid_on_outlined,
                      title: 'Nenhum talhão cadastrado',
                      message: 'Os talhões desta fazenda aparecem aqui para o '
                          'monitoramento.',
                      actionLabel: 'Novo Talhão',
                      onAction: podeCadastrar ? novoTalhao : null,
                    )
                  : Column(
                      children: [
                        for (final talhao in talhoes)
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppEspacos.xs),
                            child: ItemDeNavegacao(
                              icone: Icons.grid_on,
                              cor: context.cores.aviso,
                              titulo: talhao.nome,
                              detalhe: [
                                if (talhao.area != null)
                                  Formatos.hectares(talhao.area),
                                talhao.culturaAtual ?? 'Sem cultura',
                              ].join(' · '),
                              aoTocar: () => context.abrir(
                                  TalhaoDetailScreen(talhaoId: talhao.id!)),
                            ),
                          ),
                      ],
                    ),
            ),
      ],
    );
  }
}
