import 'package:defulo/core/repository/exclusao_recusada.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/safra/widgets/safra_do_talhao.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/features/talhao/screens/novo_talhao_screen.dart';
import 'package:defulo/features/talhao/widgets/aviso_de_carencia.dart';
import 'package:defulo/features/talhao/widgets/dados_do_talhao.dart';
import 'package:defulo/features/talhao/widgets/eventos_do_talhao.dart';
import 'package:defulo/features/talhao/widgets/talhao_status_badge.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Dados de um talhão e o histórico de eventos.
class TalhaoDetailScreen extends ConsumerWidget {
  final int talhaoId;

  const TalhaoDetailScreen({super.key, required this.talhaoId});

  Future<void> _editar(final BuildContext context, final WidgetRef ref,
      final TalhaoLocal talhao) async {
    final fazenda =
        await ref.read(fazendaPorIdProvider(talhao.fazendaId).future);
    if (fazenda != null && context.mounted) {
      await context
          .abrir(NovoTalhaoScreen(fazenda: fazenda, talhaoExistente: talhao));
    }
  }

  Future<void> _excluir(final BuildContext context, final WidgetRef ref,
      final TalhaoLocal talhao) async {
    final confirmou = await confirmar(
      context,
      titulo: 'Excluir o talhão "${talhao.nome}"?',
      mensagem: 'Não é possível desfazer.',
      acao: 'Excluir',
      destrutiva: true,
    );
    if (!confirmou) return;

    String? aviso;
    try {
      final repo = await ref.read(talhaoRepositoryProvider.future);
      await repo.deletar(talhao.id!);
    } on ExclusaoRecusada catch (e) {
      aviso = e.mensagem;
    } catch (e) {
      Logger().e('Falha ao excluir o talhão', error: e);
      aviso = 'Não foi possível excluir o talhão.';
    }
    if (!context.mounted) return;
    if (aviso == null) {
      Navigator.of(context).pop();
    } else {
      mostrarAviso(context, aviso);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final talhaoAsync = ref.watch(talhaoPorIdProvider(talhaoId));
    final talhao = talhaoAsync.valueOrNull;
    final podeAlterar =
        ref.watch(authStateProvider).valueOrNull?.podeAlterarFazendas ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(talhao == null ? 'Talhão' : 'Talhão ${talhao.nome}'),
        actions: [
          if (talhao != null && podeAlterar) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar talhão',
              onPressed: () => _editar(context, ref, talhao),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Excluir talhão',
              onPressed: () => _excluir(context, ref, talhao),
            ),
          ],
        ],
      ),
      body: talhaoAsync.when(
        loading: () => const LoadingState(),
        error: (_, __) => ErrorState(
          message: 'Não foi possível carregar o talhão.',
          onRetry: () => ref.invalidate(talhaoPorIdProvider(talhaoId)),
        ),
        data: (TalhaoLocal? talhao) => talhao == null
            ? const ErrorState(message: 'Talhão não encontrado.')
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppEspacos.md),
                child: ConteudoLimitado(
                  largura: AppLarguras.formulario,
                  child: Column(
                    children: [
                      DeFuloCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TalhaoStatusBadge(status: talhao.status ?? 'ATIVO'),
                            const SizedBox(height: AppEspacos.sm),
                            DadosDoTalhao(talhao: talhao),
                          ],
                        ),
                      ),
                      AvisoDeCarencia(talhaoId: talhao.id!),
                      const SizedBox(height: AppEspacos.lg),
                      SafraDoTalhao(talhao: talhao),
                      const SizedBox(height: AppEspacos.lg),
                      EventosDoTalhao(talhao: talhao),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
