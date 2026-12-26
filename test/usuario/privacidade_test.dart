import 'dart:convert';
import 'dart:io';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/salvar_arquivo.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/usuario/providers/saida_provider.dart';
import 'package:defulo/features/usuario/screens/meus_dados_screen.dart';
import 'package:defulo/features/usuario/widgets/escolha_de_saida.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../apoio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  prepararSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUpAll(() => initializeDateFormatting('pt_BR'));

  final canais =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory pasta;
  setUp(() {
    pasta = Directory.systemTemp.createTempSync('defulo_teste');
    canais.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => pasta.path);
  });
  tearDown(() => pasta.deleteSync(recursive: true));

  File banco(int id, [String sufixo = '']) =>
      File('${pasta.path}/defulo_$id.db$sufixo');

  Sessao sessaoDe(String perfil) => Sessao(
        token: jwt(validade: const Duration(hours: 2)),
        refreshToken: 'x',
        usuario: Usuario(id: 1, nome: 'Ana', email: 'a@b.c', perfil: perfil),
      );

  Map<String, Object?> conta(int id, String perfil) => {
        'id': id,
        'nome': 'Ana',
        'email': 'ana$id@teste.com',
        'telefone': null,
        'cpf': '52998224725',
        'perfil': perfil,
        'statusCadastro': 'APROVADO',
        'talhaoId': null,
        'dataCriacao': '2026-12-26T18:52:33.628073',
      };

  group('limpar o aparelho', () {
    late CofreFalso cofre;

    ProviderContainer app(ServidorFalso api) {
      cofre = CofreFalso(sessaoDe('PRODUTOR'));
      final container = ProviderContainer(overrides: [
        cofreDeSessaoProvider.overrideWithValue(cofre),
        authDioProvider.overrideWithValue(
            Dio()..httpClientAdapter = ServidorFalso((_) => null)),
        // Mesmo arquivo do app, sem a isolate, que não acharia o SQLite daqui.
        deFuloDatabaseProvider.overrideWith((ref) {
          final db = DeFuloDatabase.paraTeste(NativeDatabase(banco(1)));
          ref.onDispose(db.close);
          return db;
        }),
      ]);
      container.read(dioProvider).httpClientAdapter = api;
      addTearDown(container.dispose);
      return container;
    }

    Future<void> abrirBanco(ProviderContainer container) async {
      container.read(authStateProvider);
      await pumpEventQueue();
      final db = await container.read(deFuloDatabaseProvider.future);
      await db.getDeviceId();
      expect(banco(1).existsSync(), isTrue);
      banco(2).writeAsStringSync('dados de outra pessoa');
      banco(1, '-journal').writeAsStringSync('');
    }

    test('apaga só o banco de quem saiu, mesmo sem internet', () async {
      final container = app(ServidorFalso((_) => null));
      await abrirBanco(container);
      await container.read(saidaProvider).sairELimpar();

      expect(container.read(authStateProvider).value, isNull);
      expect(cofre.guardada, isNull);
      expect(pasta.listSync().map((f) => f.uri.pathSegments.last),
          ['defulo_2.db']);
    });

    test('se o servidor recusar excluir a conta, nada é apagado', () async {
      final container = app(ServidorFalso((_) => (409, {'mensagem': 'Não.'})));
      await abrirBanco(container);
      await expectLater(container.read(saidaProvider).excluirConta(),
          throwsA(isA<DioException>()));

      expect(container.read(authStateProvider).value, isNotNull);
      expect(cofre.guardada, isNotNull);
      expect(banco(1).existsSync(), isTrue);
    });

    test('conta excluída no servidor sai do aparelho', () async {
      final api = ServidorFalso((_) => (204, null));
      final container = app(api);
      await abrirBanco(container);
      await container.read(saidaProvider).excluirConta();

      expect(api.chamadas.single.method, 'DELETE');
      expect(api.chamadas.single.path, endsWith('/api/usuarios/1'));
      expect(cofre.guardada, isNull);
      expect(banco(1).existsSync(), isFalse);
    });
  });

  group('tela Meus Dados', () {
    late ServidorFalso api;
    late int statusDaExclusao;
    late List<Map<String, Object?>> contas;

    Future<ProviderContainer> abrir(WidgetTester tester, String perfil) async {
      statusDaExclusao = 409;
      contas = [conta(1, perfil)];
      api = ServidorFalso((o) => o.method == 'DELETE'
          ? (statusDaExclusao, {'mensagem': 'Recusado'})
          : o.path.contains('?')
              ? (200, {'content': contas, 'last': true})
              : (200, contas.first));
      final db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
      await db.into(db.usuariosLocal).insert(UsuariosLocalCompanion.insert(
          email: 'a@b.c',
          nome: 'Ana',
          perfil: perfil,
          createdAt: '2026-01-01',
          updatedAt: '2026-01-01'));
      await FazendaRepository(db).salvar(FazendaLocal(
          nome: 'Boa Vista',
          produtorId: 1,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026)));
      final container = ProviderContainer(overrides: [
        cofreDeSessaoProvider.overrideWithValue(CofreFalso(sessaoDe(perfil))),
        authDioProvider.overrideWithValue(
            Dio()..httpClientAdapter = ServidorFalso((_) => null)),
        deFuloDatabaseProvider.overrideWith((ref) {
          ref.onDispose(db.close);
          return db;
        }),
      ]);
      container.read(dioProvider).httpClientAdapter = api;
      container.read(authStateProvider);
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const MeusDadosScreen(usuarioId: 1),
        ),
      ));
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

    int exclusoes() => api.chamadas.where((c) => c.method == 'DELETE').length;

    testWidgets('mostra tudo o que o cadastro guarda', (tester) async {
      final app = await abrir(tester, 'PRODUTOR');
      expect(find.text('52998224725'), findsOneWidget);
      expect(find.text('26/12/2026'), findsOneWidget);
      expect(find.text('Não informado'), findsOneWidget);
      await fechar(tester, app);
    });

    testWidgets('excluir pede confirmação e explica a recusa por fazendas',
        (tester) async {
      final app = await abrir(tester, 'PRODUTOR');
      await tocar(tester, 'Excluir minha conta');
      expect(
          find.textContaining('não foi enviado será perdido'), findsOneWidget);
      await tocar(tester, 'Cancelar');
      expect(exclusoes(), 0);

      await tocar(tester, 'Excluir minha conta');
      await tocar(tester, 'Excluir conta');
      expect(exclusoes(), 1);
      expect(find.textContaining('Exclua as fazendas antes'), findsOneWidget);
      expect(app.read(authStateProvider).value, isNotNull);
      await fechar(tester, app);
    });

    testWidgets('o único administrador não consegue se excluir',
        (tester) async {
      final app = await abrir(tester, 'ADM');
      await tocar(tester, 'Excluir minha conta');
      expect(find.textContaining('único administrador'), findsOneWidget);
      expect(exclusoes(), 0);
      await fechar(tester, app);
    });

    for (final (perfil, levaFazendas) in [('PRODUTOR', true), ('ADM', false)]) {
      testWidgets('cópia dos dados de $perfil', (tester) async {
        MethodCall? pedido;
        canais.setMockMethodCallHandler(SalvarArquivo.canal, (c) async {
          pedido = c;
          return true;
        });
        addTearDown(
            () => canais.setMockMethodCallHandler(SalvarArquivo.canal, null));
        final app = await abrir(tester, perfil);
        await tocar(tester, 'Baixar meus dados');

        final argumentos = pedido!.arguments as Map;
        expect(argumentos['nome'], 'meus-dados-defulo.json');
        final copia = jsonDecode(argumentos['conteudo'] as String) as Map;
        expect((copia['cadastro'] as Map)['cpf'], '52998224725');
        expect(copia.containsKey('fazendas'), levaFazendas);
        if (levaFazendas) {
          expect(
              ((copia['fazendas'] as List).single as Map)['nome'], 'Boa Vista');
        }
        expect(find.text('Cópia salva.'), findsOneWidget);
        await fechar(tester, app);
      });
    }
  });

  for (final (toques, esperado) in [
    (['Sair'], TipoDeSaida.manter),
    (['Cancelar'], null),
    (['Sair e apagar', 'Cancelar'], null),
    (['Sair e apagar', 'Apagar mesmo assim'], TipoDeSaida.limpar),
  ]) {
    testWidgets('sair com 2 alterações por enviar: ${toques.join(', ')}',
        (tester) async {
      TipoDeSaida? escolha;
      var terminou = false;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              escolha = await escolherSaida(context, naoEnviados: 2);
              terminou = true;
            },
            child: const Text('abrir'),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 alterações ainda não foram enviadas'),
          findsOneWidget);
      for (final toque in toques) {
        await tester.tap(find.text(toque));
        await tester.pumpAndSettle();
      }
      expect(terminou, isTrue);
      expect(escolha, esperado);
    });
  }
}
