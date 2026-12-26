import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/auth/screens/login_screen.dart';
import 'package:defulo/main.dart';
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
}
