import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/database_provider.dart';
import '../model/evento_repository.dart';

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

// ---------------------------------------------------------------------------
// StateNotifier — Formulário de Evento (criar)
// ---------------------------------------------------------------------------

class EventoFormState {
  final bool isLoading;
  final String? errorMessage;
  final bool savedSuccessfully;

  const EventoFormState({
    this.isLoading = false,
    this.errorMessage,
    this.savedSuccessfully = false,
  });

  EventoFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? savedSuccessfully,
  }) {
    return EventoFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      savedSuccessfully: savedSuccessfully ?? this.savedSuccessfully,
    );
  }
}

class EventoFormNotifier extends StateNotifier<EventoFormState> {
  final EventoRepository _repository;

  EventoFormNotifier(this._repository) : super(const EventoFormState());

  Future<int?> salvar(EventoLocal evento) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final id = await _repository.salvar(evento);
      state = state.copyWith(isLoading: false, savedSuccessfully: true);
      return id;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível salvar o evento. Tente novamente.',
      );
      return null;
    }
  }

  Future<void> marcarComoExecutado(int id) async {
    await _repository.marcarComoExecutado(id);
  }
}

final eventoFormProvider =
    StateNotifierProvider.autoDispose<EventoFormNotifier, EventoFormState>((ref) {
  final repoAsync = ref.watch(eventoRepositoryProvider);
  return repoAsync.when(
    data: (repo) => EventoFormNotifier(repo),
    loading: () => throw StateError('Banco de dados ainda carregando. Aguarde.'),
    error: (e, _) => throw StateError('Erro ao inicializar repositório: $e'),
  );
});
