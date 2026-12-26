import 'package:defulo/core/services/servidor_acordando.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

void main() {
  DioException falha({DioExceptionType? tipo, int? status}) {
    final pedido = RequestOptions(path: '/x');
    return DioException(
      requestOptions: pedido,
      type: tipo ?? DioExceptionType.badResponse,
      response: status == null
          ? null
          : Response<dynamic>(requestOptions: pedido, statusCode: status),
    );
  }

  test('só demora e falha da hospedagem contam como servidor ligando', () {
    expect(servidorAcordando(falha(tipo: DioExceptionType.receiveTimeout)),
        isTrue);
    expect(servidorAcordando(falha(status: 503)), isTrue);
    expect(servidorAcordando(falha(status: 500)), isFalse);
    expect(servidorAcordando(falha(status: 401)), isFalse);
    expect(servidorAcordando(falha(tipo: DioExceptionType.connectionError)),
        isFalse);
  });

  test('desiste no limite e não espera se faltar internet', () async {
    final servidor = ServidorFalso((_) => (503, null));
    final dio = Dio()..httpClientAdapter = servidor;
    expect(
        await esperarServidor(dio,
            limite: const Duration(seconds: 1),
            intervalo: const Duration(milliseconds: 100)),
        isFalse);
    expect(servidor.chamadas.length, greaterThan(1));

    servidor.responder = (_) => null;
    await expectLater(esperarServidor(dio), throwsA(isA<DioException>()));
  });
}
