import 'dart:convert';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/fazenda/screens/nova_fazenda_screen.dart';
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

  Map<String, Object?> conta(int id, String nome, String perfil) => {
        'id': id,
        'nome': nome,
        'email': 'p$id@teste.com',
        'perfil': perfil,
        'statusCadastro': 'APROVADO',
      };

  for (final online in [true, false]) {
    testWidgets(
        'administrador cadastra fazenda para um produtor, '
        '${online ? 'com' : 'sem'} internet', (tester) async {
      final db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
      // Produtor que já veio numa sincronização, sem e-mail.
      await db.into(db.usuariosLocal).insert(UsuariosLocalCompanion.insert(
          email: 'servidor:42',
          nome: 'Carlos',
          perfil: 'PRODUTOR',
          createdAt: '2026-01-01',
          updatedAt: '2026-01-01'));
      await db.vincularIds('USUARIO', 1, 42);
      final container = ProviderContainer(overrides: [
        cofreDeSessaoProvider.overrideWithValue(CofreFalso(Sessao(
          token: jwt(validade: const Duration(hours: 2)),
          refreshToken: 'x',
          usuario:
              const Usuario(id: 1, nome: 'Adm', email: 'a@b.c', perfil: 'ADM'),
        ))),
        authDioProvider.overrideWithValue(
            Dio()..httpClientAdapter = ServidorFalso((_) => null)),
        deFuloDatabaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
      ]);
      container.read(dioProvider).httpClientAdapter =
          ServidorFalso((_) => online
              ? (
                  200,
                  {
                    'content': [
                      conta(1, 'Adm', 'ADM'),
                      conta(42, 'Carlos', 'PRODUTOR'),
                      conta(43, 'Dora', 'PRODUTOR'),
                    ],
                    'last': true,
                  }
                )
              : null);
      container.read(authStateProvider);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: AppTheme.light(), home: const NovaFazendaScreen()),
      ));
      await tester.pumpAndSettle();
      Future<void> tocar(String texto) async {
        await tester.ensureVisible(find.text(texto));
        await tester.tap(find.text(texto));
        await tester.pumpAndSettle();
      }

      await tester.enterText(
          find.widgetWithText(TextFormField, 'Nome da fazenda'), 'Boa Vista');
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Área total (hectares)'), '10');
      await tocar('Salvar Fazenda');
      expect(
          find.text('Escolha de qual produtor é a fazenda.'), findsOneWidget);
      expect(await db.select(db.syncQueue).get(), isEmpty);

      await tocar('Escolher');
      expect(find.text('Adm'), findsNothing);
      final escolhido = online ? ('Dora', 43) : ('Carlos', 42);
      await tocar(escolhido.$1);
      await tocar('Salvar Fazenda');

      final item = (await db.select(db.syncQueue).get()).single;
      final dono = (jsonDecode(item.payload) as Map)['produtorId'] as int;
      expect(await db.idRemotoDe('USUARIO', dono), escolhido.$2);

      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
