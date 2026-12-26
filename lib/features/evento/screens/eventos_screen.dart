import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/model/tipo_evento.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/evento/screens/novo_evento_screen.dart';
import 'package:defulo/features/evento/widgets/confirmar_colheita.dart';
import 'package:defulo/features/evento/widgets/evento_card.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/campo_de_data.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/lista_de_cards.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Todos os eventos de manejo.
class EventosScreen extends ConsumerWidget {
  const EventosScreen({super.key});

  Future<void> _novoEvento(
      final BuildContext context, final WidgetRef ref) async {
    final talhoes = await ref.read(todosTalhoesProvider.future);
    if (!context.mounted) return;
    if (talhoes.isEmpty) {
      mostrarAviso(context, 'Cadastre um talhão antes de registrar um evento.');
      return;
    }

    final talhao = await escolherEmLista(
      context,
      titulo: 'Selecione o talhão',
      itens: talhoes,
      icone: Icons.grid_on,
      nome: (t) => t.nome,
      detalhe: (t) => t.culturaAtual,
    );
    if (talhao != null && context.mounted) {
      await context.abrir(NovoEventoScreen(talhao: talhao));
    }
  }

  Future<void> _executar(final BuildContext context, final WidgetRef ref,
      final EventoLocal evento) async {
    // Nestes dois, a data conta para a carência: vale o dia em que foi feito.
    final colheita = evento.tipo == TipoEvento.colheita.codigo;
    DateTime? dia;
    if (colheita || evento.tipo == TipoEvento.pulverizacao.codigo) {
      dia = await escolherDia(
        context,
        inicial: evento.dataEvento,
        ultimo: DateTime.now(),
        pergunta: 'Em que dia foi feito?',
      );
      if (dia == null || !context.mounted) return;
      if (colheita &&
          !await confirmarColheita(context, ref,
              talhaoId: evento.talhaoId, dia: dia)) {
        return;
      }
    }
    try {
      final repo = await ref.read(eventoRepositoryProvider.future);
      await repo.marcarComoExecutado(evento.id!, em: dia);
    } catch (e) {
      Logger().e('Falha ao marcar o evento', error: e);
      if (context.mounted) {
        mostrarAviso(context, 'Não foi possível marcar o evento.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eventos')),
      body: ref.watch(todosEventosProvider).when(
            loading: () => const LoadingState(message: 'Carregando eventos...'),
            error: (_, __) => ErrorState(
              message: 'Não foi possível carregar os eventos.',
              onRetry: () => ref.invalidate(todosEventosProvider),
            ),
            data: (eventos) => eventos.isEmpty
                ? EmptyState(
                    icon: Icons.event_note,
                    title: 'Nenhum evento registrado',
                    message: 'Comece registrando o primeiro evento de manejo.',
                    actionLabel: 'Criar Evento',
                    onAction: () => _novoEvento(context, ref),
                  )
                : ListaDeCards(
                    itens: eventos,
                    aoAtualizar: () => sincronizarAgora(context, ref),
                    construir: (evento) => EventoCard(
                      evento: evento,
                      aoExecutar: () => _executar(context, ref, evento),
                      aoAbrir: () => context
                          .abrir(NovoEventoScreen.editar(evento: evento)),
                    ),
                  ),
          ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Novo evento',
        onPressed: () => _novoEvento(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}
