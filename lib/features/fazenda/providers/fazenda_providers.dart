import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/usuario/providers/conta_providers.dart';
import 'package:defulo/shared/formulario/formulario_notifier.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show OrderingTerm;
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

/// Produtores para o administrador escolher o dono de uma fazenda nova.
///
/// Sem internet, valem os que já apareceram neste aparelho.
final produtoresProvider =
    FutureProvider.autoDispose<List<Usuario>>((ref) async {
  try {
    final contas = await ref.watch(contaRepositoryProvider).listar();
    return [
      for (final conta in contas)
        if (conta.perfil == 'PRODUTOR')
          Usuario(
            id: conta.id,
            nome: conta.nome,
            email: conta.email,
            perfil: conta.perfil,
          ),
    ];
  } on DioException {
    final db = await ref.watch(deFuloDatabaseProvider.future);
    final locais = await (db.select(db.usuariosLocal)
          ..where((u) => u.perfil.equals('PRODUTOR'))
          ..orderBy([(u) => OrderingTerm.asc(u.nome)]))
        .get();
    return [
      for (final local in locais)
        if (await db.idRemotoDe('USUARIO', local.id) case final int id)
          Usuario(
            id: id,
            nome: local.nome,
            email: local.email,
            perfil: local.perfil,
          ),
    ];
  }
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
