import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/evento/widgets/evento_tile.dart';
import 'package:defulo/features/inspecao/model/laudo.dart';
import 'package:defulo/features/inspecao/providers/inspecao_providers.dart';
import 'package:defulo/features/inspecao/screens/laudo_screen.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/providers/safra_providers.dart';
import 'package:defulo/features/safra/screens/encerrar_safra_screen.dart';
import 'package:defulo/features/safra/screens/nova_safra_screen.dart';
import 'package:defulo/features/safra/widgets/resumo_da_safra.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Uma safra, com o resultado e o que foi registrado nela.
class SafraScreen extends ConsumerWidget {
  final int safraId;

  const SafraScreen({super.key, required this.safraId});

  Future<void> _editar(final BuildContext context, final WidgetRef ref,
      final SafraLocal safra) async {
    final talhao = await ref.read(talhaoPorIdProvider(safra.talhaoId).future);
    if (talhao != null && context.mounted) {
      await context
          .abrir(NovaSafraScreen(talhao: talhao, safraExistente: safra));
    }
  }

  Future<void> _excluir(final BuildContext context, final WidgetRef ref,
      final SafraLocal safra) async {
    final confirmou = await confirmar(
      context,
      titulo: 'Excluir esta safra?',
      mensagem: 'Os eventos e laudos continuam no talhão, sem safra. '
          'Não é possível desfazer.',
      acao: 'Excluir',
      destrutiva: true,
    );
    if (!confirmou) return;
    try {
      final repo = await ref.read(safraRepositoryProvider.future);
      await repo.deletar(safra.id!);
      if (context.mounted) Navigator.of(context).pop();
    } catch (e) {
      Logger().e('Falha ao excluir a safra', error: e);
      if (context.mounted) {
        mostrarAviso(context, 'Não foi possível excluir a safra.');
      }
    }
  }

  Future<void> _reabrir(final BuildContext context, final WidgetRef ref,
      final SafraLocal safra) async {
    final confirmou = await confirmar(
      context,
      titulo: 'Reabrir esta safra?',
      mensagem: 'O total colhido será apagado até você encerrar de novo.',
      acao: 'Reabrir',
    );
    if (!confirmou) return;
    try {
      final repo = await ref.read(safraRepositoryProvider.future);
      await repo.salvar(safra.comEncerramento());
    } catch (e) {
      Logger().e('Falha ao reabrir a safra', error: e);
      if (context.mounted) {
        mostrarAviso(context, 'Não foi possível reabrir a safra.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final safraAsync = ref.watch(safraPorIdProvider(safraId));
    final safra = safraAsync.valueOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safra'),
        actions: [
          if (safra != null) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar safra',
              onPressed: () => _editar(context, ref, safra),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Excluir safra',
              onPressed: () => _excluir(context, ref, safra),
            ),
          ],
        ],
      ),
      body: safraAsync.when(
        loading: () => const LoadingState(),
        error: (_, __) => ErrorState(
          message: 'Não foi possível carregar a safra.',
          onRetry: () => ref.invalidate(safraPorIdProvider(safraId)),
        ),
        data: (safra) => safra == null
            ? const ErrorState(message: 'Safra não encontrada.')
            : _conteudo(context, ref, safra),
      ),
    );
  }

  Widget _conteudo(
      final BuildContext context, final WidgetRef ref, final SafraLocal safra) {
    final eventos =
        (ref.watch(eventosPorTalhaoProvider(safra.talhaoId)).valueOrNull ??
                const <EventoLocal>[])
            .where((e) => e.safraId == safra.id);
    final laudos =
        (ref.watch(inspecoesPorTalhaoProvider(safra.talhaoId)).valueOrNull ??
                const <InspecoesCampoLocalData>[])
            .where((l) => l.safraId == safra.id);
    // Só pode haver uma aberta por talhão.
    final podeReabrir = !safra.aberta &&
        !(ref.watch(safrasPorTalhaoProvider(safra.talhaoId)).valueOrNull ??
                const <SafraLocal>[])
            .any((s) => s.aberta);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppEspacos.md),
      child: ConteudoLimitado(
        largura: AppLarguras.formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DeFuloCard(child: ResumoDaSafra(safra: safra)),
            const SizedBox(height: AppEspacos.md),
            if (safra.aberta)
              FilledButton(
                onPressed: () =>
                    context.abrir(EncerrarSafraScreen(safra: safra)),
                child: const Text('Encerrar safra'),
              )
            else
              OutlinedButton(
                onPressed: () =>
                    context.abrir(EncerrarSafraScreen(safra: safra)),
                child: const Text('Corrigir colheita'),
              ),
            if (podeReabrir)
              TextButton(
                onPressed: () => _reabrir(context, ref, safra),
                child: const Text('Reabrir safra'),
              ),
            const SizedBox(height: AppEspacos.lg),
            const TituloDeSecao('Eventos'),
            if (eventos.isEmpty) const Text('Nenhum evento nesta safra.'),
            for (final evento in eventos)
              Padding(
                padding: const EdgeInsets.only(bottom: AppEspacos.xs),
                child: EventoTile(evento: evento),
              ),
            const SizedBox(height: AppEspacos.lg),
            const TituloDeSecao('Laudos'),
            if (laudos.isEmpty) const Text('Nenhum laudo nesta safra.'),
            for (final laudo in laudos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(Formatos.data(laudo.data)),
                subtitle: Text('Infestação: ${laudo.nivel.label}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.abrir(LaudoScreen(laudoId: laudo.id)),
              ),
          ],
        ),
      ),
    );
  }
}
