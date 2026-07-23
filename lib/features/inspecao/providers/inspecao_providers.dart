import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import '../../../core/database/database.dart';
import '../model/inspecao_model.dart';
import '../repository/inspecao_repository.dart';

// ============================================================================
// PROVIDERS — Inspeção Fitossanitária
// ============================================================================

// ---------------------------------------------------------------------------
// Provider do banco de dados (singleton compartilhado com o resto do app)
// ---------------------------------------------------------------------------
final deFuloDatabaseProvider = FutureProvider<DeFuloDatabase>((ref) async {
  return DeFuloDatabase.getInstance();
});

// ---------------------------------------------------------------------------
// Provider do Repositório
// ---------------------------------------------------------------------------

/// Provider do [InspecaoRepository].
/// Depende do banco de dados — aguarda a inicialização do Drift.
final inspecaoRepositoryProvider = FutureProvider<InspecaoRepository>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  return InspecaoRepository(db);
});

// ---------------------------------------------------------------------------
// Providers de Listagem (Streams Reativos)
// ---------------------------------------------------------------------------

/// Stream reativo de todas as inspeções do caderno.
/// A UI se atualiza automaticamente quando um laudo é salvo ou sincronizado.
final todasInspecoesProvider = StreamProvider<List<InspecoesCampoLocalData>>((ref) async* {
  final repo = await ref.watch(inspecaoRepositoryProvider.future);
  yield* repo.watchTodasInspecoes();
});

/// Stream reativo de inspeções de um talhão específico.
/// Parametrizado pelo ID do talhão.
final inspecoesPorTalhaoProvider = StreamProvider.family<
    List<InspecoesCampoLocalData>, int>((ref, talhaoId) async* {
  final repo = await ref.watch(inspecaoRepositoryProvider.future);
  yield* repo.watchInspecoesByTalhao(talhaoId);
});

/// Contagem de laudos pendentes de sincronização.
/// Usado para exibir badge na bottom navigation bar.
final inspecoesPendentesCountProvider = FutureProvider<int>((ref) async {
  final repo = await ref.watch(inspecaoRepositoryProvider.future);
  return repo.contarPendentes();
});

// ---------------------------------------------------------------------------
// StateNotifier — Controle do Formulário de Inspeção
// ---------------------------------------------------------------------------

/// Estado do formulário de nova inspeção.
class InspecaoFormState {
  final bool isLoading;
  final String? errorMessage;
  final bool savedSuccessfully;

  const InspecaoFormState({
    this.isLoading = false,
    this.errorMessage,
    this.savedSuccessfully = false,
  });

  InspecaoFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? savedSuccessfully,
  }) {
    return InspecaoFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      savedSuccessfully: savedSuccessfully ?? this.savedSuccessfully,
    );
  }
}

/// Notifier que gerencia o ciclo de vida do formulário de inspeção.
///
/// Garante o padrão Local-First: [salvar] resolve em < 100ms porque
/// só persiste no SQLite local — não faz chamada de rede.
class InspecaoFormNotifier extends StateNotifier<InspecaoFormState> {
  final InspecaoRepository _repository;
  final Logger _logger = Logger();

  InspecaoFormNotifier(this._repository) : super(const InspecaoFormState());

  /// Salva a inspeção localmente e encaminha para a fila de sincronização.
  ///
  /// Retorna o ID local gerado. Em caso de erro, atualiza o estado de erro
  /// para que a UI possa exibir uma mensagem adequada ao agrônomo.
  Future<int?> salvar(InspecaoLocal inspecao) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final localId = await _repository.salvarInspecao(inspecao);
      _logger.i('✅ [Form] Laudo #$localId salvo com sucesso');

      state = state.copyWith(
        isLoading: false,
        savedSuccessfully: true,
      );

      return localId;
    } catch (e) {
      _logger.e('❌ [Form] Erro ao salvar laudo', error: e);
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível salvar o laudo. Tente novamente.',
      );
      return null;
    }
  }

  /// Reseta o estado após navegação (ex: voltar da tela de formulário).
  void resetar() {
    state = const InspecaoFormState();
  }
}

/// Provider do [InspecaoFormNotifier].
/// Recriado a cada vez que a tela de formulário é aberta (autoDispose).
final inspecaoFormProvider = StateNotifierProvider.autoDispose<
    InspecaoFormNotifier, InspecaoFormState>((ref) {
  // Lança exceção amigável se o banco ainda não foi inicializado
  final repoAsync = ref.watch(inspecaoRepositoryProvider);
  return repoAsync.when(
    data: (repo) => InspecaoFormNotifier(repo),
    loading: () => throw StateError(
      'Banco de dados ainda carregando. Aguarde.',
    ),
    error: (e, _) => throw StateError(
      'Erro ao inicializar repositório: $e',
    ),
  );
});
