import 'package:defulo/app.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:defulo/features/auth/screens/login_screen.dart';
import 'package:defulo/features/inicio/screens/main_tab_screen.dart';
import 'package:defulo/features/inspecao/screens/inspecao_form_screen.dart';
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

  Future<ProviderContainer> abrir(
    WidgetTester tester, {
    required CofreFalso cofre,
    required ServidorFalso servidor,
    Widget app = const DeFuloApp(),
  }) async {
    final db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    final container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(cofre),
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
    await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: app));
    await tester.pumpAndSettle();
    return container;
  }

  /// Desmonta tudo antes do fim do teste, para não sobrar timer do banco.
  Future<void> fechar(WidgetTester tester, ProviderContainer container) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('sessão expirada leva ao login e volta ao painel',
      (tester) async {
    final vencida = sessao(token: jwt(validade: const Duration(minutes: -5)));
    final servidor = ServidorFalso((o) => o.path.endsWith('/login')
        ? (200, sessao().toJson())
        : (401, {'mensagem': 'Sua sessão expirou.'}));
    final app =
        await abrir(tester, cofre: CofreFalso(vencida), servidor: servidor);

    expect(find.byType(MainTabScreen), findsOneWidget);
    await tester.tap(find.textContaining('Sua sessão expirou'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('ana@teste.com'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'senha');
    await tester.ensureVisible(find.text('Entrar'));
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.textContaining('Sua sessão expirou'), findsNothing);
    await fechar(tester, app);
  });

  testWidgets('sair pelo perfil aberto sobre o painel mostra o login',
      (tester) async {
    final app = await abrir(tester,
        cofre: CofreFalso(sessao()),
        servidor: ServidorFalso((_) => (204, null)));
    await tester.tap(find.byIcon(Icons.person_outlined).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sair da Conta'));
    await tester.tap(find.text('Sair da Conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sair da Conta'), findsNothing);
    await fechar(tester, app);
  });

  for (final (perfil, pode) in [('PRODUTOR', false), ('ENGENHEIRO', true)]) {
    testWidgets('formulário de laudo para $perfil', (tester) async {
      final base = sessao();
      final app = await abrir(tester,
          cofre: CofreFalso(Sessao(
            token: base.token,
            refreshToken: base.refreshToken,
            usuario:
                Usuario(id: 77, nome: 'Ana', email: 'a@b.c', perfil: perfil),
          )),
          servidor: ServidorFalso((_) => (200, {})));
      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.push(
          MaterialPageRoute<void>(builder: (_) => const InspecaoFormScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('Só engenheiros'),
          pode ? findsNothing : findsOneWidget);
      expect(find.text('Escolher'), pode ? findsOneWidget : findsNothing);
      await fechar(tester, app);
    });
  }
}
