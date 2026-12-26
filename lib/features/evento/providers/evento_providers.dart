import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/shared/formulario/formulario_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================================
// PROVIDERS — Evento de Manejo
// ============================================================================

final eventoRepositoryProvider = FutureProvider<EventoRepository>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  return EventoRepository(db);
});

/// Stream reativo com os eventos de um talhão específico.
final eventosPorTalhaoProvider =
    StreamProvider.family<List<EventoLocal>, int>((ref, talhaoId) async* {
  final repo = await ref.watch(eventoRepositoryProvider.future);
  yield* repo.watchPorTalhao(talhaoId);
});

/// Stream reativo com todos os eventos cadastrados.
final todosEventosProvider = StreamProvider<List<EventoLocal>>((ref) async* {
  final repo = await ref.watch(eventoRepositoryProvider.future);
  yield* repo.watchTodos();
});

/// Salvamento do formulário. Recriado a cada vez que a tela é aberta.
final eventoFormProvider = StateNotifierProvider.autoDispose<
    FormularioNotifier<EventoLocal>, EstadoDoFormulario>(
  (ref) => FormularioNotifier(
    (item) async =>
        (await ref.read(eventoRepositoryProvider.future)).salvar(item),
    'Não foi possível salvar o evento. Tente novamente.',
  ),
);
