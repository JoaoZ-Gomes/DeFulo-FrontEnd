import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/evento/screens/eventos_screen.dart';
import 'package:defulo/features/evento/widgets/evento_tile.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Os três eventos mais recentes.
class EventosRecentes extends ConsumerWidget {
  const EventosRecentes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        TituloDeSecao(
          'Eventos Recentes',
          acao: TextButton(
            onPressed: () => context.abrir(const EventosScreen()),
            child: const Text('Ver todos'),
          ),
        ),
        ref.watch(todosEventosProvider).when(
              loading: () => const LoadingState(),
              error: (_, __) => ErrorState(
                message: 'Não foi possível carregar os eventos.',
                onRetry: () => ref.invalidate(todosEventosProvider),
              ),
              data: (eventos) => eventos.isEmpty
                  ? const EmptyState(
                      icon: Icons.event_note,
                      title: 'Nenhum evento ainda',
                      message:
                          'Os eventos de manejo registrados aparecem aqui.',
                    )
                  : Column(
                      children: [
                        for (final evento in eventos.take(3))
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppEspacos.xs),
                            child: EventoTile(evento: evento),
                          ),
                      ],
                    ),
            ),
      ],
    );
  }
}
