import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/model/safra_repository.dart';
import 'package:defulo/shared/formulario/formulario_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final safraRepositoryProvider = FutureProvider<SafraRepository>((ref) async =>
    SafraRepository(await ref.watch(deFuloDatabaseProvider.future)));

final safrasPorTalhaoProvider =
    StreamProvider.family<List<SafraLocal>, int>((ref, talhaoId) async* {
  final repo = await ref.watch(safraRepositoryProvider.future);
  yield* repo.watchPorTalhao(talhaoId);
});

final safraPorIdProvider =
    StreamProvider.family<SafraLocal?, int>((ref, id) async* {
  final repo = await ref.watch(safraRepositoryProvider.future);
  yield* repo.watchPorId(id);
});

/// Salvamento do formulário. Recriado a cada vez que a tela é aberta.
final safraFormProvider = StateNotifierProvider.autoDispose<
    FormularioNotifier<SafraLocal>, EstadoDoFormulario>(
  (ref) => FormularioNotifier(
    (safra) async =>
        (await ref.read(safraRepositoryProvider.future)).salvar(safra),
    'Não foi possível salvar a safra. Tente novamente.',
  ),
);
