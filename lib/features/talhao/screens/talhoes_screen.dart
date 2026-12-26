import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/evento/screens/novo_evento_screen.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/features/talhao/screens/novo_talhao_screen.dart';
import 'package:defulo/features/talhao/screens/talhao_detail_screen.dart';
import 'package:defulo/features/talhao/widgets/talhao_card.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/lista_de_cards.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Talhões de uma fazenda ou, sem [fazendaId], de todas.
class TalhoesScreen extends ConsumerWidget {
  final int? fazendaId;

  const TalhoesScreen({super.key, this.fazendaId});

  Future<void> _novoTalhao(
      final BuildContext context, final WidgetRef ref) async {
    final todas = await ref.read(todasFazendasProvider.future);
    final fazendas = fazendaId == null
        ? todas
        : todas.where((fazenda) => fazenda.id == fazendaId).toList();
    if (!context.mounted) return;
    if (fazendas.isEmpty) {
      mostrarAviso(context, 'Cadastre uma fazenda antes de criar um talhão.');
      return;
    }

    final fazenda = fazendaId != null
        ? fazendas.first
        : await escolherEmLista(
            context,
            titulo: 'Selecione a fazenda',
            itens: fazendas,
            icone: Icons.location_city,
            nome: (f) => f.nome,
            detalhe: (f) => f.localizacao,
          );
    if (fazenda != null && context.mounted) {
      await context.abrir(NovoTalhaoScreen(fazenda: fazenda));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = fazendaId;
    final talhoesProvider =
        id == null ? todosTalhoesProvider : talhoesPorFazendaProvider(id);
    final podeCadastrar =
        ref.watch(authStateProvider).valueOrNull?.podeAlterarFazendas ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Talhões')),
      body: ref.watch(talhoesProvider).when(
            loading: () => const LoadingState(message: 'Carregando talhões...'),
            error: (_, __) => ErrorState(
              message: 'Não foi possível carregar os talhões.',
              onRetry: () => ref.invalidate(talhoesProvider),
            ),
            data: (talhoes) => talhoes.isEmpty
                ? EmptyState(
                    icon: Icons.grid_on_outlined,
                    title: 'Nenhum talhão cadastrado',
                    message: podeCadastrar
                        ? 'Cadastre um talhão para começar a monitorar a '
                            'lavoura.'
                        : 'Os talhões a que você tem acesso aparecem aqui.',
                    actionLabel: 'Novo Talhão',
                    onAction:
                        podeCadastrar ? () => _novoTalhao(context, ref) : null,
                  )
                : ListaDeCards(
                    itens: talhoes,
                    aoAtualizar: () => sincronizarAgora(context, ref),
                    construir: (talhao) => TalhaoCard(
                      talhao: talhao,
                      aoAbrir: () => context
                          .abrir(TalhaoDetailScreen(talhaoId: talhao.id!)),
                      aoRegistrarEvento: () =>
                          context.abrir(NovoEventoScreen(talhao: talhao)),
                    ),
                  ),
          ),
      floatingActionButton: podeCadastrar
          ? FloatingActionButton(
              heroTag: null,
              tooltip: 'Novo talhão',
              onPressed: () => _novoTalhao(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
