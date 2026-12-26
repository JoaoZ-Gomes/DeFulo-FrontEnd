import 'dart:async';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

FazendaLocal fazenda(String nome, {int? id}) => FazendaLocal(
      id: id,
      nome: nome,
      areaTotal: 10,
      produtorId: 1,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  prepararSqlite();
  late DeFuloDatabase db;
  setUp(() => db = DeFuloDatabase.paraTeste(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('o detalhe acompanha a edição da fazenda', () async {
    final container = ProviderContainer(
        overrides: [deFuloDatabaseProvider.overrideWith((ref) => db)]);
    addTearDown(container.dispose);
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda('Antes'));
    final nomes = <String?>[];
    container.listen(fazendaPorIdProvider(id), (_, valor) {
      if (valor.hasValue) nomes.add(valor.value?.nome);
    });
    await container.read(fazendaPorIdProvider(id).future);

    await repo.salvar(fazenda('Depois', id: id));
    await pumpEventQueue();

    expect(nomes, ['Antes', 'Depois']);
  });

  test('o formulário pode abrir e salvar antes de o banco carregar', () async {
    final banco = Completer<DeFuloDatabase>();
    final container = ProviderContainer(overrides: [
      deFuloDatabaseProvider.overrideWith((ref) => banco.future)
    ]);
    addTearDown(container.dispose);
    container.listen(fazendaFormProvider, (_, __) {});

    final salvando =
        container.read(fazendaFormProvider.notifier).salvar(fazenda('Nova'));
    expect(container.read(fazendaFormProvider).isLoading, isTrue);
    banco.complete(db);

    expect(await salvando, isNotNull);
    expect(container.read(fazendaFormProvider).isLoading, isFalse);
  });
}
