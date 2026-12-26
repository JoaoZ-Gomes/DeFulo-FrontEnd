import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/features/usuario/model/conta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final contaRepositoryProvider =
    Provider<ContaRepository>((ref) => ContaRepository(ref.watch(dioProvider)));

/// Contas do servidor, buscadas de novo a cada vez que a tela é aberta.
final contasProvider = FutureProvider.autoDispose<List<Conta>>(
    (ref) => ref.watch(contaRepositoryProvider).listar());

final contaPorIdProvider = FutureProvider.autoDispose.family<Conta, int>(
    (ref, id) => ref.watch(contaRepositoryProvider).buscar(id));

/// Talhão já enviado ao servidor, com o id que ele tem lá.
typedef TalhaoDoServidor = ({int id, String nome, String fazenda});

final talhoesDoServidorProvider =
    FutureProvider.autoDispose<List<TalhaoDoServidor>>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  final talhoes = await ref.watch(todosTalhoesProvider.future);
  final fazendas = {
    for (final f in await ref.watch(todasFazendasProvider.future)) f.id: f.nome,
  };
  return [
    for (final talhao in talhoes)
      if (await db.idRemotoDe('TALHAO', talhao.id!) case final int id)
        (
          id: id,
          nome: talhao.nome,
          fazenda: fazendas[talhao.fazendaId] ?? '',
        ),
  ];
});
