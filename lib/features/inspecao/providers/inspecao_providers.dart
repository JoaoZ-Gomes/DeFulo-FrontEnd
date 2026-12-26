import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:defulo/features/inspecao/repository/inspecao_repository.dart';
import 'package:defulo/shared/formulario/formulario_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================================
// PROVIDERS — Inspeção Fitossanitária
// ============================================================================

// ---------------------------------------------------------------------------
// Provider do Repositório
// ---------------------------------------------------------------------------

/// Provider do [InspecaoRepository].
/// Depende do banco de dados — aguarda a inicialização do Drift.
final inspecaoRepositoryProvider =
    FutureProvider<InspecaoRepository>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  return InspecaoRepository(db);
});

// ---------------------------------------------------------------------------
// Providers de Listagem (Streams Reativos)
// ---------------------------------------------------------------------------

/// Stream reativo de todas as inspeções do caderno.
/// A UI se atualiza automaticamente quando um laudo é salvo ou sincronizado.
final todasInspecoesProvider =
    StreamProvider<List<InspecoesCampoLocalData>>((ref) async* {
  final repo = await ref.watch(inspecaoRepositoryProvider.future);
  yield* repo.watchTodasInspecoes();
});

/// Stream reativo de inspeções de um talhão específico.
/// Parametrizado pelo ID do talhão.
final inspecoesPorTalhaoProvider =
    StreamProvider.family<List<InspecoesCampoLocalData>, int>(
        (ref, talhaoId) async* {
  final repo = await ref.watch(inspecaoRepositoryProvider.future);
  yield* repo.watchInspecoesByTalhao(talhaoId);
});

/// Salvamento do formulário. Recriado a cada vez que a tela é aberta.
final inspecaoFormProvider = StateNotifierProvider.autoDispose<
    FormularioNotifier<InspecaoLocal>, EstadoDoFormulario>(
  (ref) => FormularioNotifier(
    (item) async => (await ref.read(inspecaoRepositoryProvider.future))
        .salvarInspecao(item),
    'Não foi possível salvar o laudo. Tente novamente.',
  ),
);
