import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/shared/formulario/formulario_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================================
// PROVIDERS — Fazenda
// ============================================================================

/// Provider do [FazendaRepository]. Depende do banco — aguarda o Drift.
final fazendaRepositoryProvider =
    FutureProvider<FazendaRepository>((ref) async {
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
    StreamProvider.family<FazendaLocal?, int>((ref, id) async* {
  final repo = await ref.watch(fazendaRepositoryProvider.future);
  yield* repo.watchPorId(id);
});

/// Salvamento do formulário. Recriado a cada vez que a tela é aberta.
final fazendaFormProvider = StateNotifierProvider.autoDispose<
    FormularioNotifier<FazendaLocal>, EstadoDoFormulario>(
  (ref) => FormularioNotifier(
    (item) async =>
        (await ref.read(fazendaRepositoryProvider.future)).salvar(item),
    'Não foi possível salvar a fazenda. Tente novamente.',
  ),
);
