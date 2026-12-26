import 'dart:async';

import 'package:defulo/core/config/api_config.dart';
import 'package:defulo/core/services/falha_da_api.dart';
import 'package:defulo/core/services/servidor_acordando.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

export 'package:defulo/core/services/sessao.dart' show Usuario;

/// Login recusado, com uma mensagem pronta para mostrar na tela.
class FalhaDeLogin implements Exception {
  final String mensagem;
  const FalhaDeLogin(this.mensagem);

  @override
  String toString() => mensagem;
}

/// Não há sessão aceita pelo servidor: é preciso entrar de novo.
class SessaoExpirada implements Exception {
  const SessaoExpirada();
}

/// Sessão do app: `loading` ao abrir, depois a pessoa conectada ou `null`.
class AuthStateNotifier extends StateNotifier<AsyncValue<Usuario?>> {
  final Dio _dio;
  final CofreDeSessao _cofre;
  final _logger = Logger();

  Sessao? _sessao;
  Future<String>? _renovacao;

  AuthStateNotifier({required Dio dio, required CofreDeSessao cofre})
      : _dio = dio,
        _cofre = cofre,
        super(const AsyncValue.loading()) {
    _restaurar();
  }

  /// Reabre a última sessão sem depender de internet.
  Future<void> _restaurar() async {
    try {
      // Sem limite, um cofre que não responde prenderia o app na abertura.
      _sessao = await _cofre.ler().timeout(const Duration(seconds: 10));
    } catch (e) {
      _logger.w('Sessão guardada ilegível; será preciso entrar de novo',
          error: e);
    }
    if (mounted) state = AsyncValue.data(_sessao?.usuario);
  }

  /// Lança [FalhaDeLogin] se não der certo.
  ///
  /// Se o servidor estiver ligando, chama [aoEsperar] e tenta de novo quando
  /// ele responder.
  Future<void> login(
    String email,
    String senha, {
    void Function()? aoEsperar,
  }) async {
    final Sessao sessao;
    try {
      Future<Response<Map<String, dynamic>>> enviar() => _dio.post(
            '$apiBaseUrl/api/auth/login',
            data: {'email': email.trim(), 'senha': senha},
          );
      Response<Map<String, dynamic>> resposta;
      try {
        resposta = await enviar();
      } on DioException catch (e) {
        if (!servidorAcordando(e)) rethrow;
        aoEsperar?.call();
        if (!await esperarServidor(_dio)) rethrow;
        resposta = await enviar();
      }
      sessao = Sessao.fromJson(resposta.data!);
    } on DioException catch (e) {
      throw FalhaDeLogin(mensagemDaFalha(
        e,
        padrao:
            'O servidor não conseguiu fazer o login agora. Tente mais tarde.',
      ));
    } catch (e) {
      _logger.e('Resposta de login inesperada', error: e);
      throw const FalhaDeLogin(
          'O servidor respondeu de um jeito inesperado. Tente novamente.');
    }

    _sessao = sessao;
    await _guardar(sessao);
    if (mounted) state = AsyncValue.data(sessao.usuario);
  }

  /// Troca a senha e desconecta os outros aparelhos; este continua conectado.
  ///
  /// Recebe o cliente que envia o token. Lança [DioException] se o servidor
  /// recusar.
  Future<void> trocarSenha(
    Dio dio, {
    required String atual,
    required String nova,
  }) async {
    final sessao = _sessao;
    if (sessao == null) throw const SessaoExpirada();
    await dio.put<void>('$apiBaseUrl/api/auth/senha', data: {
      'senhaAtual': atual,
      'novaSenha': nova,
      'refreshToken': sessao.refreshToken,
    });
    try {
      await renovar();
    } catch (e) {
      // A senha já mudou; o token se renova sozinho no próximo envio.
      _logger.w('Token não renovado após a troca de senha', error: e);
    }
  }

  /// Mostra o nome novo depois que a pessoa edita os próprios dados.
  Future<void> atualizarNome(String nome) async {
    final sessao = _sessao;
    if (sessao == null) return;
    final atualizada = sessao.comNome(nome);
    _sessao = atualizada;
    await _guardar(atualizada);
    if (mounted) state = AsyncValue.data(atualizada.usuario);
  }

  /// Sai da conta neste aparelho. Os dados locais continuam guardados, a não
  /// ser que [aoSair] os apague; ele roda antes de avisar o servidor.
  Future<void> logout({Future<void> Function()? aoSair}) async {
    final sessao = _sessao;
    _sessao = null;
    try {
      await _cofre.apagar();
    } finally {
      if (mounted) state = const AsyncValue.data(null);
    }
    await aoSair?.call();
    if (sessao == null) return;
    try {
      await _dio.post<void>(
        '$apiBaseUrl/api/auth/logout',
        data: {'refreshToken': sessao.refreshToken},
      );
    } on DioException {
      // Sem internet, a sessão vence sozinha no servidor; o código já saiu daqui.
    }
  }

  /// Token pronto para uso, renovado se necessário.
  ///
  /// Lança [SessaoExpirada] ou, sem internet, [DioException].
  Future<String> tokenValido() async {
    final sessao = _sessao;
    if (sessao == null || (state.valueOrNull?.sessaoExpirada ?? false)) {
      throw const SessaoExpirada();
    }
    return sessao.tokenVencido ? await renovar() : sessao.token;
  }

  /// Pedidos simultâneos compartilham a mesma renovação.
  Future<String> renovar() =>
      _renovacao ??= _renovar().whenComplete(() => _renovacao = null);

  Future<String> _renovar() async {
    final sessao = _sessao;
    if (sessao == null) throw const SessaoExpirada();
    try {
      final resposta = await _dio.post<Map<String, dynamic>>(
        '$apiBaseUrl/api/auth/refresh',
        data: {'refreshToken': sessao.refreshToken},
      );
      final token = resposta.data!['token'] as String;
      // A pessoa pode ter saído ou trocado de conta durante a espera.
      if (!identical(sessao, _sessao)) throw const SessaoExpirada();
      final renovada = sessao.comToken(token);
      _sessao = renovada;
      await _guardar(renovada);
      return token;
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
      if (identical(sessao, _sessao) && mounted) {
        state = AsyncValue.data(sessao.usuario.comSessaoExpirada());
      }
      throw const SessaoExpirada();
    }
  }

  Future<void> _guardar(Sessao sessao) async {
    try {
      await _cofre.gravar(sessao);
    } catch (e) {
      // A sessão vale até fechar o app; só não reabre sozinha.
      _logger.e('Não foi possível guardar a sessão no aparelho', error: e);
    }
  }
}

final cofreDeSessaoProvider = Provider<CofreDeSessao>((ref) => CofreDeSessao());

/// Cliente das rotas de login, que não levam token.
final authDioProvider = Provider<Dio>((ref) => Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    )));

final authStateProvider =
    StateNotifierProvider<AuthStateNotifier, AsyncValue<Usuario?>>((ref) {
  return AuthStateNotifier(
    dio: ref.watch(authDioProvider),
    cofre: ref.watch(cofreDeSessaoProvider),
  );
});
