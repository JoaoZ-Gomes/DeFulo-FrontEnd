import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/usuario/screens/trocar_senha_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

void main() {
  late ServidorFalso api;
  late ServidorFalso auth;
  late CofreFalso cofre;
  final tokenNovo = jwt(validade: const Duration(hours: 2), id: 'novo');

  Future<ProviderContainer> abrir(WidgetTester tester) async {
    cofre = CofreFalso(sessao());
    auth = ServidorFalso((_) => (200, {'token': tokenNovo}));
    final container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(cofre),
      authDioProvider.overrideWithValue(Dio()..httpClientAdapter = auth),
    ]);
    addTearDown(container.dispose);
    container.read(dioProvider).httpClientAdapter = api;
    container.read(authStateProvider);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const TrocarSenhaScreen())),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> enviar(WidgetTester tester,
      {String repeticao = 'nova-1'}) async {
    for (final (campo, valor) in [
      ('Senha atual', 'antiga'),
      ('Senha nova', 'nova-1'),
      ('Repita a senha nova', repeticao),
    ]) {
      await tester.enterText(find.widgetWithText(TextFormField, campo), valor);
    }
    final botao = find.widgetWithText(FilledButton, 'Trocar Senha');
    await tester.ensureVisible(botao);
    await tester.tap(botao);
    await tester.pumpAndSettle();
  }

  testWidgets('troca a senha e mantém este aparelho conectado', (tester) async {
    api = ServidorFalso((_) => (204, null));
    final app = await abrir(tester);
    await enviar(tester);

    expect(api.chamadas.single.data, {
      'senhaAtual': 'antiga',
      'novaSenha': 'nova-1',
      'refreshToken': 'codigo',
    });
    expect(cofre.guardada!.token, tokenNovo);
    expect(app.read(authStateProvider).value!.sessaoExpirada, isFalse);
    expect(find.byType(TrocarSenhaScreen), findsNothing);
    expect(find.text('Senha trocada.'), findsOneWidget);
  });

  testWidgets('senha atual errada aparece e não desconecta', (tester) async {
    api = ServidorFalso(
        (_) => (400, {'mensagem': 'A senha atual está incorreta.'}));
    final app = await abrir(tester);
    await enviar(tester);

    expect(find.text('A senha atual está incorreta.'), findsOneWidget);
    expect(auth.chamadas, isEmpty);
    expect(app.read(authStateProvider).value, isNotNull);
  });

  testWidgets('repetição diferente não é enviada', (tester) async {
    api = ServidorFalso((_) => (204, null));
    await abrir(tester);
    await enviar(tester, repeticao: 'outra-1');
    expect(find.text('As senhas não são iguais.'), findsOneWidget);
    expect(api.chamadas, isEmpty);
  });
}
