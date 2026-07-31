import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/database_provider.dart';
import '../model/talhao_repository.dart';

// ============================================================================
// PROVIDERS — Talhão
// ============================================================================

final talhaoRepositoryProvider = FutureProvider<TalhaoRepository>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  return TalhaoRepository(db);
});

/// Stream reativo com os talhões de uma fazenda específica.
final talhoesPorFazendaProvider =
    StreamProvider.family<List<TalhaoLocal>, int>((ref, fazendaId) async* {
  final repo = await ref.watch(talhaoRepositoryProvider.future);
  yield* repo.watchPorFazenda(fazendaId);
});

/// Stream reativo com todos os talhões (usado na aba geral de Talhões).
final todosTalhoesProvider = StreamProvider<List<TalhaoLocal>>((ref) async* {
  final repo = await ref.watch(talhaoRepositoryProvider.future);
  yield* repo.watchTodos();
});

/// Busca um talhão específico por id.
final talhaoPorIdProvider = FutureProvider.family<TalhaoLocal?, int>((ref, id) async {
  final repo = await ref.watch(talhaoRepositoryProvider.future);
  return repo.buscarPorId(id);
});

// ---------------------------------------------------------------------------
// StateNotifier — Formulário de Talhão (criar/editar)
// ---------------------------------------------------------------------------

class TalhaoFormState {
  final bool isLoading;
  final String? errorMessage;
  final bool savedSuccessfully;

  const TalhaoFormState({
    this.isLoading = false,
    this.errorMessage,
    this.savedSuccessfully = false,
  });

  TalhaoFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? savedSuccessfully,
  }) {
    return TalhaoFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      savedSuccessfully: savedSuccessfully ?? this.savedSuccessfully,
    );
  }
}

class TalhaoFormNotifier extends StateNotifier<TalhaoFormState> {
  final TalhaoRepository _repository;

  TalhaoFormNotifier(this._repository) : super(const TalhaoFormState());

  Future<int?> salvar(TalhaoLocal talhao) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final id = await _repository.salvar(talhao);
      state = state.copyWith(isLoading: false, savedSuccessfully: true);
      return id;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível salvar o talhão. Tente novamente.',
      );
      return null;
    }
  }
}

final talhaoFormProvider =
    StateNotifierProvider.autoDispose<TalhaoFormNotifier, TalhaoFormState>((ref) {
  final repoAsync = ref.watch(talhaoRepositoryProvider);
  return repoAsync.when(
    data: (repo) => TalhaoFormNotifier(repo),
    loading: () => throw StateError('Banco de dados ainda carregando. Aguarde.'),
    error: (e, _) => throw StateError('Erro ao inicializar repositório: $e'),
  );
});
