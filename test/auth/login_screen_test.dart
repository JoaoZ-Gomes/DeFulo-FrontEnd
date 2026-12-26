import 'package:defulo/app.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/auth/screens/login_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

void main() {
  testWidgets('erro de login aparece e mantém o que foi digitado',
      (tester) async {
    final servidor =
        ServidorFalso((_) => (401, {'mensagem': 'Email ou senha incorretos.'}));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        cofreDeSessaoProvider.overrideWithValue(CofreFalso()),
        authDioProvider.overrideWithValue(Dio()..httpClientAdapter = servidor),
      ],
      child: const DeFuloApp(),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'ana@teste.com');
    await tester.enterText(find.byType(TextField).last, 'errada');
    await tester.ensureVisible(find.text('Entrar'));
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Email ou senha incorretos.'), findsOneWidget);
    expect(find.text('ana@teste.com'), findsOneWidget);
  });

  testWidgets('espera o servidor que está ligando e entra sozinho',
      (tester) async {
    var ligado = false;
    final servidor = ServidorFalso((o) {
      if (!ligado) return (503, null);
      return (200, o.path.endsWith('/login') ? sessao().toJson() : null);
    });
    final container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(CofreFalso()),
      authDioProvider.overrideWithValue(Dio()..httpClientAdapter = servidor),
    ]);
    addTearDown(container.dispose);
    container.read(authStateProvider);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: AppTheme.light(), home: const LoginScreen()),
    ));
    await tester.enterText(find.byType(TextField).first, 'ana@teste.com');
    await tester.enterText(find.byType(TextField).last, 'segredo');
    await tester.ensureVisible(find.text('Entrar'));
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.textContaining('está ligando'), findsOneWidget);
    expect(container.read(authStateProvider).value, isNull);

    ligado = true;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(container.read(authStateProvider).value!.nome, 'Ana');
    expect(servidor.total('/login'), 2);
    expect(find.textContaining('está ligando'), findsNothing);
  });
}
