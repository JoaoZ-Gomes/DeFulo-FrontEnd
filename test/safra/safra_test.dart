import 'dart:convert';

import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/repository/exclusao_recusada.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/screens/novo_evento_screen.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/model/safra_repository.dart';
import 'package:defulo/features/safra/screens/safra_screen.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/screens/talhao_detail_screen.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../apoio.dart';

void main() {
  prepararSqlite();
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final agora = DateTime.now();
  final hoje = DateTime(agora.year, agora.month, agora.day);
  final plantio = DateTime(hoje.year, hoje.month, hoje.day - 100);
  late DeFuloDatabase db;
  late ProviderContainer container;

  EventoLocal evento({
    double? custo,
    String status = 'EXECUTADO',
    int carencia = 0,
  }) =>
      EventoLocal(
        talhaoId: 1,
        tipo: 'PULVERIZACAO',
        dataEvento: agora,
        custo: custo,
        status: status,
        dados: {
          'aplicacao': Aplicacao(produtos: [
            ProdutoAplicado(
                nome: 'Fungicida',
                dose: 1,
                unidade: 'L/ha',
                carenciaDias: carencia),
          ]).toJson(),
        },
        createdAt: agora,
        updatedAt: agora,
      );
  SafraLocal safra({DateTime? fim, double? kg}) => SafraLocal(
      talhaoId: 1,
      cultura: 'Soja',
      dataPlantio: plantio,
      areaHa: 10,
      encerradaEm: fim,
      producaoKg: kg);

  final talhao = TalhaoLocal(
      id: 1,
      fazendaId: 1,
      nome: '01',
      area: 12.5,
      culturaAtual: 'Milho',
      createdAt: agora,
      updatedAt: agora);

  Future<void> semear() async {
    db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    await FazendaRepository(db).salvar(FazendaLocal(
        nome: 'Boa Vista', produtorId: 1, createdAt: agora, updatedAt: agora));
    await TalhaoRepository(db).salvar(TalhaoLocal(
        fazendaId: 1,
        nome: '01',
        area: 12.5,
        culturaAtual: 'Milho',
        createdAt: agora,
        updatedAt: agora));
  }

  Future<List<SafraLocal>> safras() async =>
      (await db.select(db.safrasLocal).get()).map(SafraLocal.fromRow).toList();
  Future<List<EventoLocal>> eventos() =>
      EventoRepository(db).listarPorTalhao(1);
  Future<Map<String, dynamic>> ultimoDaFila() async =>
      jsonDecode((await db.select(db.syncQueue).get()).last.payload)
          as Map<String, dynamic>;

  group('regras', () {
    setUp(semear);
    tearDown(() => db.close());

    test('só o evento criado com a safra aberta entra nela', () async {
      await EventoRepository(db).salvar(evento());
      final id = await SafraRepository(db).salvar(safra());
      await EventoRepository(db).salvar(evento());
      expect((await eventos()).map((e) => e.safraId), [null, id]);
      // Abrir a safra troca a cultura do talhão.
      expect(
          (await db.select(db.talhoesLocal).get()).single.culturaAtual, 'Soja');

      await SafraRepository(db).salvar(
          (await safras()).single.comEncerramento(em: hoje, producaoKg: 36000));
      await EventoRepository(db).salvar(evento());
      expect((await eventos()).last.safraId, isNull);
      expect((await safras()).single.produtividade, 60);
    });

    test('recusa a segunda safra aberta, mas aceita depois de encerrar',
        () async {
      final repo = SafraRepository(db);
      await repo.salvar(safra());
      await expectLater(repo.salvar(safra()), throwsStateError);
      final primeira = (await safras()).single;
      await repo.salvar(primeira.comEncerramento(em: hoje, producaoKg: 0));
      await repo.salvar(safra());
      await expectLater(repo.salvar(primeira), throwsStateError);
      expect(await safras(), hasLength(2));
    });

    test('excluir a safra mantém os eventos; talhão com safra não sai',
        () async {
      final id = await SafraRepository(db).salvar(safra());
      await expectLater(
          TalhaoRepository(db).deletar(1), throwsA(isA<ExclusaoRecusada>()));
      await EventoRepository(db).salvar(evento());
      await SafraRepository(db).deletar(id);
      expect((await eventos()).single.safraId, isNull);
    });

    test('custo soma só o que foi executado', () {
      expect(
          SafraLocal.custoDe([
            evento(custo: 100.5),
            evento(custo: 50),
            evento(),
            evento(custo: 999, status: 'PENDENTE'),
            evento(custo: 999, status: 'CANCELADO'),
          ]),
          150.5);
    });

    test('apagar o custo de um evento chega ao servidor', () async {
      await EventoRepository(db).salvar(evento(custo: 10));
      final salvo = (await eventos()).single;
      await EventoRepository(db).salvar(EventoLocal(
          id: salvo.id,
          talhaoId: 1,
          tipo: salvo.tipo,
          dataEvento: salvo.dataEvento,
          createdAt: agora,
          updatedAt: agora));
      expect((await eventos()).single.custo, isNull);
      expect((await ultimoDaFila())['custo'], 0);
    });
  });

  Future<void> abrir(WidgetTester tester, Widget tela) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(CofreFalso(sessao())),
      authDioProvider.overrideWithValue(
          Dio()..httpClientAdapter = ServidorFalso((_) => null)),
      connectivityServiceProvider.overrideWithValue(ConexaoFalsa()),
      deFuloDatabaseProvider.overrideWith((ref) {
        ref.onDispose(db.close);
        return db;
      }),
    ]);
    container.read(dioProvider).httpClientAdapter = ServidorFalso((_) => null);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: AppTheme.light(), home: tela),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> fechar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  Finder campo(String rotulo) => find.widgetWithText(TextFormField, rotulo);

  testWidgets('abre a safra pelo talhão e separa os eventos antigos',
      (tester) async {
    await semear();
    await EventoRepository(db).salvar(evento());
    await abrir(tester, const TalhaoDetailScreen(talhaoId: 1));
    expect(find.text('Sem safra'), findsNothing);

    await tocar(tester, find.text('Abrir Safra'));
    // Cultura e área vêm do talhão.
    expect(find.widgetWithText(TextFormField, 'Milho'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '12,5'), findsOneWidget);
    await tester.enterText(campo('Cultivar (opcional)'), 'AG 8088');
    await tocar(tester, find.widgetWithText(FilledButton, 'Abrir Safra'));

    expect(find.text('Milho (AG 8088)'), findsOneWidget);
    expect(find.text('Sem safra'), findsOneWidget);
    expect((await safras()).single.areaHa, 12.5);
    await fechar(tester);
  });

  testWidgets('evento guarda o custo', (tester) async {
    await semear();
    await SafraRepository(db).salvar(safra());
    await abrir(tester, NovoEventoScreen(talhao: talhao));
    await tester.enterText(campo('Descrição / Observações'), 'Irrigação');
    await tester.enterText(campo(r'Custo total em R$ (opcional)'), '1.250,505');
    await tocar(tester, find.text('Salvar Evento'));
    final salvo = (await eventos()).single;
    expect(salvo.custo, 1250.51);
    expect(salvo.safraId, 1);
    await fechar(tester);
  });

  testWidgets('encerra em toneladas e mostra produtividade e custo',
      (tester) async {
    await semear();
    await SafraRepository(db).salvar(safra());
    await EventoRepository(db).salvar(evento(custo: 5000));
    await abrir(tester, const SafraScreen(safraId: 1));
    expect(find.textContaining(Formatos.dinheiro(500)), findsOneWidget);

    await tocar(tester, find.text('Encerrar safra'));
    await tocar(tester, find.text('Encerrar'));
    expect(find.text('Informe o valor.'), findsOneWidget);
    await tester.enterText(campo('Total colhido no talhão'), '36');
    await tocar(tester, find.text('Sacas de 60 kg'));
    await tocar(tester, find.text('Toneladas').last);
    expect(find.text('Produtividade: 60 sacas por hectare'), findsOneWidget);
    await tocar(tester, find.text('Encerrar'));

    expect(find.text('Encerrada'), findsOneWidget);
    expect(find.text('60 sacas por hectare'), findsOneWidget);
    expect((await safras()).single.producaoKg, 36000);

    await tocar(tester, find.text('Reabrir safra'));
    await tocar(tester, find.text('Reabrir'));
    expect((await safras()).single.aberta, isTrue);
    expect((await ultimoDaFila())['encerradaEm'], isNull);
    await fechar(tester);
  });

  testWidgets('encerrar com o talhão em carência pede confirmação',
      (tester) async {
    await semear();
    await SafraRepository(db).salvar(safra());
    await EventoRepository(db).salvar(evento(carencia: 30));
    await abrir(tester, const SafraScreen(safraId: 1));
    await tocar(tester, find.text('Encerrar safra'));
    await tester.enterText(campo('Total colhido no talhão'), '600');
    await tocar(tester, find.text('Encerrar'));
    expect(find.text('Talhão em carência'), findsOneWidget);
    await tocar(tester, find.text('Cancelar').last);
    expect((await safras()).single.aberta, isTrue);
    await fechar(tester);
  });
}
