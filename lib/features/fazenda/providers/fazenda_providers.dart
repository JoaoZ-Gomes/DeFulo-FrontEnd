import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/database_provider.dart';
import '../model/fazenda_repository.dart';

// ============================================================================
// PROVIDERS — Fazenda
// ============================================================================

/// Provider do [FazendaRepository]. Depende do banco — aguarda o Drift.
final fazendaRepositoryProvider = FutureProvider<FazendaRepository>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  return FazendaRepository(db);
});

/// Stream reativo com todas as fazendas cadastradas.
final todasFazendasProvider = StreamProvider<List<FazendaLocal>>((ref) async* {
  final repo = await ref.watch(fazendaRepositoryProvider.future);
  yield* repo.watchTodas();
});

/// Busca uma fazenda específica por id (usado na tela de detalhe/edição).
final fazendaPorIdProvider =
    FutureProvider.family<FazendaLocal?, int>((ref, id) async {
  final repo = await ref.watch(fazendaRepositoryProvider.future);
  return repo.buscarPorId(id);
});

// ---------------------------------------------------------------------------
// StateNotifier — Formulário de Fazenda (criar/editar)
// ---------------------------------------------------------------------------

class FazendaFormState {
  final bool isLoading;
  final String? errorMessage;
  final bool savedSuccessfully;

  const FazendaFormState({
    this.isLoading = false,
    this.errorMessage,
    this.savedSuccessfully = false,
  });

  FazendaFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? savedSuccessfully,
  }) {
    return FazendaFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      savedSuccessfully: savedSuccessfully ?? this.savedSuccessfully,
    );
  }
}

class FazendaFormNotifier extends StateNotifier<FazendaFormState> {
  final FazendaRepository _repository;

  FazendaFormNotifier(this._repository) : super(const FazendaFormState());

  Future<int?> salvar(FazendaLocal fazenda) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final id = await _repository.salvar(fazenda);
      state = state.copyWith(isLoading: false, savedSuccessfully: true);
      return id;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível salvar a fazenda. Tente novamente.',
      );
      return null;
    }
  }
}

final fazendaFormProvider = StateNotifierProvider.autoDispose<
    FazendaFormNotifier, FazendaFormState>((ref) {
  final repoAsync = ref.watch(fazendaRepositoryProvider);
  return repoAsync.when(
    data: (repo) => FazendaFormNotifier(repo),
    loading: () => throw StateError('Banco de dados ainda carregando. Aguarde.'),
    error: (e, _) => throw StateError('Erro ao inicializar repositório: $e'),
  );
});
