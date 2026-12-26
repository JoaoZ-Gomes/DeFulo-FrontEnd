import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:defulo/core/connectivity/connectivity_service.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';

/// Usa o SQLite do sistema, com o nome que a distribuição der a ele.
void prepararSqlite() {
  open.overrideFor(OperatingSystem.linux, () {
    for (final nome in ['libsqlite3.so', 'libsqlite3.so.0']) {
      try {
        return DynamicLibrary.open(nome);
      } catch (_) {
        // tenta o próximo nome
      }
    }
    throw StateError(
        'Instale o SQLite para rodar os testes: ${Platform.version}');
  });
}

String jwt({required Duration validade, String id = ''}) {
  String parte(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final exp = DateTime.now().add(validade).millisecondsSinceEpoch ~/ 1000;
  return '${parte({'alg': 'HS256'})}.${parte({'exp': exp, 'jti': id})}.x';
}

Sessao sessao({String? token, int id = 77}) => Sessao(
      token: token ?? jwt(validade: const Duration(hours: 2)),
      refreshToken: 'codigo',
      usuario: Usuario(
          id: id, nome: 'Ana', email: 'ana@teste.com', perfil: 'PRODUTOR'),
    );

class CofreFalso implements CofreDeSessao {
  Sessao? guardada;
  CofreFalso([this.guardada]);

  @override
  Future<Sessao?> ler() async => guardada;
  @override
  Future<void> gravar(Sessao sessao) async => guardada = sessao;
  @override
  Future<void> apagar() async => guardada = null;
}

/// Responde cada chamada com a função dada; null simula falta de internet.
class ServidorFalso implements HttpClientAdapter {
  final chamadas = <RequestOptions>[];
  (int, Object?)? Function(RequestOptions) responder;
  ServidorFalso(this.responder);

  int total(String rota) => chamadas.where((c) => c.path.endsWith(rota)).length;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    chamadas.add(options);
    final resposta = responder(options);
    if (resposta == null) {
      throw DioException(
          requestOptions: options, type: DioExceptionType.connectionError);
    }
    return ResponseBody.fromString(jsonEncode(resposta.$2), resposta.$1,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType]
        });
  }

  @override
  void close({bool force = false}) {}
}

class ConexaoFalsa extends Fake implements ConnectivityService {
  final _mudancas = StreamController<bool>.broadcast();
  @override
  bool isOnline;
  ConexaoFalsa({this.isOnline = true});

  void mudar(bool online) {
    isOnline = online;
    _mudancas.add(online);
  }

  @override
  Future<void> get pronto async {}
  @override
  Future<void> verificar() async {}
  @override
  Stream<bool> get onlineStateStream => _mudancas.stream;
  @override
  bool shouldAlertUserAboutInstability() => false;
}
