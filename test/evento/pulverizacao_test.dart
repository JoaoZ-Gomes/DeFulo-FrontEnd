import 'dart:convert';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/screens/novo_evento_screen.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../apoio.dart';
import 'carencia_test.dart' show aplicacao;

void main() {
  prepararSqlite();
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final agora = DateTime.now();
  late DeFuloDatabase db;
  late EventoRepository eventos;
  late TalhaoLocal talhao;

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    eventos = EventoRepository(db);
    final fazendaId = await FazendaRepository(db).salvar(FazendaLocal(
        nome: 'Boa', produtorId: 1, createdAt: agora, updatedAt: agora));
    final id = await TalhaoRepository(db).salvar(TalhaoLocal(
        fazendaId: fazendaId, nome: '01', createdAt: agora, updatedAt: agora));
    talhao = TalhaoLocal(
        id: id,
        fazendaId: fazendaId,
        nome: '01',
        area: 8,
        createdAt: agora,
        updatedAt: agora);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        deFuloDatabaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: NovoEventoScreen(talhao: talhao),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> fechar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> preencher(WidgetTester tester, String campo, String valor) =>
      tester.enterText(find.widgetWithText(TextFormField, campo).last, valor);

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto));
    await tester.pumpAndSettle();
  }

  testWidgets('exige produto, dose e carência e envia a mistura',
      (tester) async {
    await abrir(tester);
    await tocar(tester, 'Pulverização');
    await tocar(tester, 'Salvar Evento');
    expect(find.text('Informe o produto.'), findsOneWidget);
    expect(find.text('Informe o valor.'), findsOneWidget);
    expect(find.text('Informe de 0 a 365 dias.'), findsOneWidget);
    expect(await eventos.listarPorTalhao(talhao.id!), isEmpty);

    await preencher(tester, 'Nome comercial', 'Fungicida A');
    await preencher(tester, 'Dose', '0.500');
    await preencher(tester, 'Carência em dias (veja a bula)', '30');
    await tocar(tester, 'Adicionar produto da mistura');
    await preencher(tester, 'Nome comercial', 'Óleo B');
    await preencher(tester, 'Dose', '1');
    await preencher(tester, 'Carência em dias (veja a bula)', '0');
    await tocar(tester, 'Já foi executado');
    await tocar(tester, 'Salvar Evento');

    final salvo = (await eventos.listarPorTalhao(talhao.id!)).single;
    expect(salvo.executado, isTrue);
    expect(salvo.aplicacao!.produtos.map((p) => p.nome),
        ['Fungicida A', 'Óleo B']);
    expect(salvo.aplicacao!.produtos.first.dose, 0.5);
    expect(salvo.aplicacao!.areaHa, 8);
    final fila = await db.getPendingItems();
    final enviado = jsonDecode(fila.last.payload) as Map<String, dynamic>;
    expect((enviado['aplicacao'] as Map)['produtos'], hasLength(2));
    await fechar(tester);
  });

  testWidgets('colheita em carência avisa e só salva se confirmar',
      (tester) async {
    await abrir(tester);
    final anterior = aplicacao(agora, const {'Fungicida A': 30});
    await eventos.salvar(EventoLocal(
      talhaoId: talhao.id!,
      tipo: anterior.tipo,
      dataEvento: agora,
      dados: anterior.dados,
      status: 'EXECUTADO',
      createdAt: agora,
      updatedAt: agora,
    ));
    await tocar(tester, 'Colheita');
    await preencher(tester, 'Descrição / Observações', 'Colheita do talhão');
    await tocar(tester, 'Salvar Evento');
    expect(find.textContaining('carência de Fungicida A'), findsOneWidget);

    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.text('Cancelar')));
    await tester.pumpAndSettle();
    expect(await eventos.listarPorTalhao(talhao.id!), hasLength(1));

    await tocar(tester, 'Salvar Evento');
    await tocar(tester, 'Registrar');
    expect(await eventos.listarPorTalhao(talhao.id!), hasLength(2));
    await fechar(tester);
  });
}
