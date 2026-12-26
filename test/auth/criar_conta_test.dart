import 'package:defulo/app.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/auth/screens/criar_conta_screen.dart';
import 'package:defulo/features/auth/screens/login_screen.dart';
import 'package:defulo/features/inicio/screens/main_tab_screen.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

void main() {
  prepararSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
    await tester.tap(alvo);
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> abrirCadastro(
      WidgetTester tester, ServidorFalso servidor) async {
    final db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(CofreFalso()),
      authDioProvider.overrideWithValue(Dio()..httpClientAdapter = servidor),
      connectivityServiceProvider.overrideWithValue(ConexaoFalsa()),
      deFuloDatabaseProvider.overrideWith((ref) {
        ref.onDispose(db.close);
        return db;
      }),
    ]);
    container.read(dioProvider).httpClientAdapter = ServidorFalso((_) => (
          200,
          {'items': <Object>[], 'serverTimestamp': '2026-03-10T12:00:00Z'}
        ));
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const DeFuloApp()));
    await tester.pumpAndSettle();
    await tocar(tester, find.text('Criar conta'));
    return container;
  }

  Future<void> preencher(WidgetTester tester,
      {String repeticao = 'segredo'}) async {
    for (final (campo, valor) in [
      ('Nome completo', 'Ana Souza'),
      ('E-mail', 'ana@teste.com'),
      ('Senha', 'segredo'),
      ('Repita a senha', repeticao),
    ]) {
      await tester.enterText(find.widgetWithText(TextFormField, campo), valor);
    }
  }

  final botao = find.widgetWithText(FilledButton, 'Criar Conta');

  Future<void> fechar(WidgetTester tester, ProviderContainer app) async {
    await tester.pumpWidget(const SizedBox());
    app.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('produtor cria a conta e já entra', (tester) async {
    final servidor = ServidorFalso((o) => o.path.endsWith('/login')
        ? (200, sessao().toJson())
        : (201, <String, Object>{}));
    final app = await abrirCadastro(tester, servidor);
    await preencher(tester);
    await tocar(tester, botao);

    expect(servidor.total('/api/produtores'), 1);
    expect(servidor.chamadas.first.data, {
      'nome': 'Ana Souza',
      'email': 'ana@teste.com',
      'senha': 'segredo',
      'telefone': null,
    });
    expect(find.byType(MainTabScreen), findsOneWidget);
    expect(find.byType(CriarContaScreen), findsNothing);
    await fechar(tester, app);
  });

  testWidgets('engenheiro fica aguardando aprovação', (tester) async {
    final servidor = ServidorFalso((_) => (201, <String, Object>{}));
    final app = await abrirCadastro(tester, servidor);
    await tocar(tester, find.text('Engenheiro'));
    expect(find.textContaining('precisa aprovar'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(
            TextFormField, 'CREA (opcional, necessário para o PDF do laudo)'),
        'BA-12345/D');
    await preencher(tester);
    await tocar(tester, botao);

    expect(servidor.total('/api/engenheiros'), 1);
    expect((servidor.chamadas.single.data as Map)['crea'], 'BA-12345/D');
    expect(servidor.total('/login'), 0);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('administrador aprovar'), findsOneWidget);
    await fechar(tester, app);
  });

  testWidgets('recusa do servidor aparece e mantém o que foi digitado',
      (tester) async {
    final app = await abrirCadastro(
        tester,
        ServidorFalso((_) =>
            (400, {'mensagem': 'Este email já está cadastrado no sistema.'})));
    await preencher(tester);
    await tocar(tester, botao);

    expect(
        find.text('Este email já está cadastrado no sistema.'), findsOneWidget);
    expect(find.text('Ana Souza'), findsOneWidget);
    await fechar(tester, app);
  });

  testWidgets('senhas diferentes não são enviadas', (tester) async {
    final servidor = ServidorFalso((_) => (201, <String, Object>{}));
    final app = await abrirCadastro(tester, servidor);
    await preencher(tester, repeticao: 'outra');
    await tocar(tester, botao);

    expect(find.text('As senhas não são iguais.'), findsOneWidget);
    expect(servidor.chamadas, isEmpty);
    await fechar(tester, app);
  });
}
