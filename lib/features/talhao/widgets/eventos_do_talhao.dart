import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/evento/screens/novo_evento_screen.dart';
import 'package:defulo/features/evento/widgets/evento_tile.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/providers/safra_providers.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Histórico de eventos do [talhao].
class EventosDoTalhao extends ConsumerWidget {
  final TalhaoLocal talhao;

  const EventosDoTalhao({super.key, required this.talhao});

  Future<void> _excluir(final BuildContext context, final WidgetRef ref,
      final EventoLocal evento) async {
    final confirmou = await confirmar(
      context,
      titulo: 'Excluir este evento?',
      mensagem: 'Não é possível desfazer.',
      acao: 'Excluir',
      destrutiva: true,
    );
    if (!confirmou) return;
    try {
      final repo = await ref.read(eventoRepositoryProvider.future);
      await repo.deletar(evento.id!);
    } catch (e) {
      Logger().e('Falha ao excluir o evento', error: e);
      if (context.mounted) {
        mostrarAviso(context, 'Não foi possível excluir o evento.');
      }
    }
  }

  /// Os eventos de cada safra e, por último, os que não têm safra.
  static Iterable<(String, List<EventoLocal>)> _porSafra(
      final List<EventoLocal> eventos, final List<SafraLocal> safras) {
    final ids = {for (final safra in safras) safra.id};
    return [
      for (final safra in safras)
        (safra.nome, eventos.where((e) => e.safraId == safra.id).toList()),
      ('Sem safra', eventos.where((e) => !ids.contains(e.safraId)).toList()),
    ].where((grupo) => grupo.$2.isNotEmpty);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventosProvider = eventosPorTalhaoProvider(talhao.id!);
    final safras = ref.watch(safrasPorTalhaoProvider(talhao.id!)).valueOrNull ??
        const <SafraLocal>[];
    void novoEvento() => context.abrir(NovoEventoScreen(talhao: talhao));

    return Column(
      children: [
        TituloDeSecao(
          'Histórico de Eventos',
          acao: TextButton.icon(
            onPressed: novoEvento,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Novo'),
          ),
        ),
        ref.watch(eventosProvider).when(
              loading: () => const LoadingState(),
              error: (_, __) => ErrorState(
                message: 'Não foi possível carregar os eventos.',
                onRetry: () => ref.invalidate(eventosProvider),
              ),
              data: (eventos) => eventos.isEmpty
                  ? EmptyState(
                      icon: Icons.history,
                      title: 'Nenhum evento recente',
                      message: 'Não há registros de manejo para este talhão.',
                      actionLabel: 'Adicionar Evento',
                      onAction: novoEvento,
                    )
                  : Column(
                      children: [
                        for (final (nome, grupo)
                            in _porSafra(eventos, safras)) ...[
                          if (safras.isNotEmpty) TituloDeSecao(nome),
                          for (final evento in grupo)
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppEspacos.xs),
                              child: EventoTile(
                                evento: evento,
                                aoExcluir: () => _excluir(context, ref, evento),
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
      ],
    );
  }
}
