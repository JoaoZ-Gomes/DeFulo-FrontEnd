import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/usuario/screens/editar_dados_screen.dart';
import 'package:defulo/features/usuario/screens/usuarios_screen.dart';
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

  Map<String, Object?> conta(int id, String nome, String perfil,
          {String status = 'APROVADO'}) =>
      {
        'id': id,
        'nome': nome,
        'email': 'pessoa$id@teste.com',
        'telefone': '7499999',
        'perfil': perfil,
        'statusCadastro': status,
        'talhaoId': null,
      };

  /// Servidor com estado: aprovar, recusar e editar mudam a lista.
  late List<Map<String, Object?>> contas;
  late ServidorFalso servidor;
  setUp(() {
    contas = [
      conta(1, 'Beto', 'RTV'),
      conta(2, 'Marina', 'ENGENHEIRO', status: 'PENDENTE'),
    ];
    servidor = ServidorFalso((o) {
      if (o.path.contains('?')) {
        // Duas páginas, para garantir que a lista vem inteira.
        final pagina = o.path.contains('page=0') ? 0 : 1;
        return (
          200,
          {
            'content': contas.skip(pagina).take(1).toList(),
            'last': pagina + 1 >= contas.length,
          }
        );
      }
      final partes = o.path.split('/api/usuarios/').last.split('/');
      final alvo = contas.firstWhere((c) => '${c['id']}' == partes.first);
      if (o.method == 'DELETE') contas.remove(alvo);
      if (partes.last == 'aprovacao') alvo['statusCadastro'] = 'APROVADO';
      if (o.data is Map) alvo.addAll((o.data as Map).cast());
      return (200, alvo);
    });
  });

  Future<ProviderContainer> abrir(WidgetTester tester, Widget tela,
      {String perfil = 'ADM', bool comTalhao = false}) async {
    final db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    if (comTalhao) {
      final hoje = DateTime(2026);
      await db.into(db.usuariosLocal).insert(UsuariosLocalCompanion.insert(
          email: 'p@t.com',
          nome: 'P',
          perfil: 'PRODUTOR',
          createdAt: '2026-01-01',
          updatedAt: '2026-01-01'));
      await FazendaRepository(db).salvar(FazendaLocal(
          nome: 'Boa Vista', produtorId: 1, createdAt: hoje, updatedAt: hoje));
      for (final nome in ['Só no aparelho', 'Norte']) {
        await TalhaoRepository(db).salvar(TalhaoLocal(
            fazendaId: 1, nome: nome, createdAt: hoje, updatedAt: hoje));
      }
      await db.vincularIds('TALHAO', 2, 50);
    }
    final container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(CofreFalso(Sessao(
        token: jwt(validade: const Duration(hours: 2)),
        refreshToken: 'x',
        usuario: Usuario(id: 1, nome: 'Beto', email: 'a@b.c', perfil: perfil),
      ))),
      authDioProvider.overrideWithValue(
          Dio()..httpClientAdapter = ServidorFalso((_) => null)),
      deFuloDatabaseProvider.overrideWith((ref) {
        ref.onDispose(db.close);
        return db;
      }),
    ]);
    container.read(dioProvider).httpClientAdapter = servidor;
    // No app, a sessão já está aberta quando se chega a estas telas.
    container.read(authStateProvider);
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => tela)),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto).last);
    await tester.pumpAndSettle();
  }

  Future<void> fechar(WidgetTester tester, ProviderContainer app) async {
    await tester.pumpWidget(const SizedBox());
    app.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('pendente vem primeiro e pode ser aprovado', (tester) async {
    final app = await abrir(tester, const UsuariosScreen());
    expect(tester.getTopLeft(find.text('Marina')).dy,
        lessThan(tester.getTopLeft(find.text('Beto')).dy));

    await tocar(tester, 'Aprovar');
    expect(servidor.total('/2/aprovacao'), 1);
    expect(find.text('Aguardando'), findsNothing);
    expect(find.text('Marina já pode entrar no app.'), findsOneWidget);
    await fechar(tester, app);
  });

  testWidgets('recusar só apaga depois de confirmar', (tester) async {
    final app = await abrir(tester, const UsuariosScreen());
    await tocar(tester, 'Recusar');
    await tocar(tester, 'Cancelar');
    expect(servidor.chamadas.where((c) => c.method == 'DELETE'), isEmpty);

    await tocar(tester, 'Recusar');
    await tocar(tester, 'Recusar');
    expect(servidor.chamadas.where((c) => c.method == 'DELETE').single.path,
        endsWith('/api/usuarios/2'));
    expect(find.text('Marina'), findsNothing);
    await fechar(tester, app);
  });

  testWidgets('vincula o RTV ao id que o talhão tem no servidor',
      (tester) async {
    final app = await abrir(tester, const UsuariosScreen(), comTalhao: true);
    await tocar(tester, 'Vincular talhão');
    expect(find.text('Só no aparelho'), findsNothing);
    await tocar(tester, 'Norte');

    final envio = servidor.chamadas.singleWhere((c) => c.method == 'PUT');
    expect(envio.path, endsWith('/api/usuarios/1'));
    expect(envio.data, {'talhaoId': 50});
    expect(find.text('Norte · Boa Vista'), findsOneWidget);
    await fechar(tester, app);
  });

  testWidgets('quem não é administrador não vê as contas', (tester) async {
    final app = await abrir(tester, const UsuariosScreen(), perfil: 'PRODUTOR');
    expect(find.text('Sem permissão'), findsOneWidget);
    expect(servidor.chamadas, isEmpty);
    await fechar(tester, app);
  });

  testWidgets('sem internet, explica e deixa tentar de novo', (tester) async {
    final certo = servidor.responder;
    servidor.responder = (_) => null;
    final app = await abrir(tester, const UsuariosScreen());
    expect(find.textContaining('Sem conexão com o servidor'), findsOneWidget);

    servidor.responder = certo;
    await tocar(tester, 'Tentar novamente');
    expect(find.text('Marina'), findsOneWidget);
    await fechar(tester, app);
  });

  testWidgets('editar dados salva no servidor e troca o nome no app',
      (tester) async {
    final app = await abrir(tester, const EditarDadosScreen(usuarioId: 1));
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Nome completo'), 'Beto Lima');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Telefone (opcional)'), '');
    await tocar(tester, 'Salvar Alterações');

    expect(servidor.chamadas.last.data, {'nome': 'Beto Lima', 'telefone': ''});
    expect(app.read(authStateProvider).value!.nome, 'Beto Lima');
    expect(app.read(cofreDeSessaoProvider), isA<CofreFalso>());
    expect(
        (app.read(cofreDeSessaoProvider) as CofreFalso).guardada!.usuario.nome,
        'Beto Lima');
    expect(find.byType(EditarDadosScreen), findsNothing);
    await fechar(tester, app);
  });
}
