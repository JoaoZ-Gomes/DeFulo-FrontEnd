import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/shared/formulario/formulario_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
final talhaoPorIdProvider =
    StreamProvider.family<TalhaoLocal?, int>((ref, id) async* {
  final repo = await ref.watch(talhaoRepositoryProvider.future);
  yield* repo.watchPorId(id);
});

/// Salvamento do formulário. Recriado a cada vez que a tela é aberta.
final talhaoFormProvider = StateNotifierProvider.autoDispose<
    FormularioNotifier<TalhaoLocal>, EstadoDoFormulario>(
  (ref) => FormularioNotifier(
    (item) async =>
        (await ref.read(talhaoRepositoryProvider.future)).salvar(item),
    'Não foi possível salvar o talhão. Tente novamente.',
  ),
);
