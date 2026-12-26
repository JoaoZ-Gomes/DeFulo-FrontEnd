import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

void main() {
  final vencido = jwt(validade: const Duration(minutes: -5));
  final novo = jwt(validade: const Duration(hours: 2), id: 'novo');

  late ServidorFalso login;
  late ServidorFalso api;
  late CofreFalso cofre;

  Future<ProviderContainer> abrirApp() async {
    final container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(cofre),
      authDioProvider.overrideWithValue(Dio()..httpClientAdapter = login),
    ]);
    addTearDown(container.dispose);
    container.read(authStateProvider);
    await pumpEventQueue();
    container.read(dioProvider).httpClientAdapter = api;
    return container;
  }

  setUp(() {
    cofre = CofreFalso();
    login = ServidorFalso((_) => (200, {'token': novo}));
    api = ServidorFalso((_) => (200, {}));
  });

  Future<String> erroDoLogin((int, Object?)? resposta) async {
    login.responder = (_) => resposta;
    final app = await abrirApp();
    try {
      await app.read(authStateProvider.notifier).login('a@b.c', 'x');
    } on FalhaDeLogin catch (e) {
      expect(app.read(authStateProvider).value, isNull);
      expect(cofre.guardada, isNull);
      return e.mensagem;
    }
    fail('deveria recusar');
  }

  test('login certo guarda a sessão com os dados do servidor', () async {
    login.responder = (_) => (200, sessao().toJson());
    final app = await abrirApp();
    expect(app.read(authStateProvider).value, isNull);

    await app
        .read(authStateProvider.notifier)
        .login(' ana@teste.com ', ' senha ');

    expect(login.chamadas.single.data,
        {'email': 'ana@teste.com', 'senha': ' senha '});
    expect(app.read(authStateProvider).value!.id, 77);
    expect(cofre.guardada!.refreshToken, 'codigo');
  });

  test('login recusado mostra o motivo dado pelo servidor', () async {
    expect(await erroDoLogin((401, {'mensagem': 'Aguardando aprovação.'})),
        'Aguardando aprovação.');
    expect(
        await erroDoLogin((
          400,
          {
            'campos': {'email': 'Email inválido.'}
          }
        )),
        'Email inválido.');
    expect(await erroDoLogin(null), contains('Sem conexão'));
    expect(await erroDoLogin((500, null)), contains('Tente mais tarde'));
    expect(await erroDoLogin((200, {})), contains('inesperado'));
  });

  test('reabre conectado mesmo sem internet e com token vencido', () async {
    cofre.guardada = sessao(token: vencido);
    login.responder = (_) => null;

    final app = await abrirApp();

    expect(app.read(authStateProvider).value!.nome, 'Ana');
    await expectLater(
        app.read(dioProvider).get<dynamic>('/x'), throwsA(isA<DioException>()));
    expect(api.chamadas, isEmpty);
    expect(app.read(authStateProvider).value!.sessaoExpirada, isFalse);
  });

  test('envia o token e não o envia na verificação de conexão', () async {
    cofre.guardada = sessao(token: novo);
    final app = await abrirApp();

    await app.read(dioProvider).get<dynamic>('/api/sync/pull');
    await app.read(dioProvider).get<dynamic>('/api/health');

    expect(api.chamadas[0].headers['Authorization'], 'Bearer $novo');
    expect(api.chamadas[1].headers['Authorization'], isNull);
    expect(login.chamadas, isEmpty);
  });

  test('token vencido é renovado uma vez para pedidos simultâneos', () async {
    cofre.guardada = sessao(token: vencido);
    final app = await abrirApp();
    final dio = app.read(dioProvider);

    await Future.wait([dio.get<dynamic>('/a'), dio.get<dynamic>('/b')]);

    expect(login.total('/refresh'), 1);
    expect(login.chamadas.single.data, {'refreshToken': 'codigo'});
    expect(api.chamadas.map((c) => c.headers['Authorization']),
        everyElement('Bearer $novo'));
    expect(cofre.guardada!.token, novo);
  });

  test('401 com token aparentemente válido renova e repete uma vez', () async {
    cofre.guardada = sessao();
    api.responder = (o) =>
        o.headers['Authorization'] == 'Bearer $novo' ? (200, {}) : (401, {});
    var app = await abrirApp();
    await app.read(dioProvider).get<dynamic>('/a');
    expect(api.chamadas, hasLength(2));

    api.chamadas.clear();
    api.responder = (_) => (401, {});
    app = await abrirApp();
    await expectLater(
        app.read(dioProvider).get<dynamic>('/a'), throwsA(isA<DioException>()));
    expect(api.chamadas, hasLength(2));
  });

  test('sessão recusada pelo servidor avisa sem desconectar a pessoa',
      () async {
    cofre.guardada = sessao(token: vencido);
    login.responder = (_) => (401, {'mensagem': 'Sua sessão expirou.'});
    final app = await abrirApp();
    final dio = app.read(dioProvider);

    await expectLater(dio.get<dynamic>('/a'), throwsA(isA<DioException>()));
    await expectLater(dio.get<dynamic>('/b'), throwsA(isA<DioException>()));

    final usuario = app.read(authStateProvider).value!;
    expect((usuario.id, usuario.sessaoExpirada), (77, true));
    expect(login.total('/refresh'), 1);

    login.responder = (_) => (200, sessao(token: novo).toJson());
    await app.read(authStateProvider.notifier).login('ana@teste.com', 'x');
    expect(app.read(authStateProvider).value!.sessaoExpirada, isFalse);
    await dio.get<dynamic>('/c');
  });

  test('sair apaga a sessão, com ou sem internet', () async {
    for (final resposta in [(204, null), null]) {
      cofre.guardada = sessao();
      login.responder = (_) => resposta;
      final app = await abrirApp();

      await app.read(authStateProvider.notifier).logout();

      expect(cofre.guardada, isNull);
      expect(app.read(authStateProvider).value, isNull);
      expect(login.chamadas.last.data, {'refreshToken': 'codigo'});
    }
  });
}
