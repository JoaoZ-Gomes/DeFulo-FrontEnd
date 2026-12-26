import 'package:defulo/core/config/api_config.dart';
import 'package:dio/dio.dart';

/// Se a falha é de um servidor que hibernou e está ligando.
///
/// Nesse caso a hospedagem aceita a conexão, mas não responde a tempo ou
/// devolve 502, 503 ou 504. Sem internet, a conexão nem começa.
bool servidorAcordando(DioException erro) =>
    erro.type == DioExceptionType.receiveTimeout ||
    const [502, 503, 504].contains(erro.response?.statusCode);

/// Espera o servidor responder. Devolve `false` se ele não ligar até [limite].
///
/// Lança [DioException] se a falha for outra, como falta de internet.
Future<bool> esperarServidor(
  Dio dio, {
  Duration limite = const Duration(minutes: 8),
  Duration intervalo = const Duration(seconds: 5),
}) async {
  final espera = Stopwatch()..start();
  while (espera.elapsed < limite) {
    try {
      await dio.get<dynamic>('$apiBaseUrl/api/health');
      return true;
    } on DioException catch (e) {
      if (!servidorAcordando(e)) rethrow;
    }
    await Future<void>.delayed(intervalo);
  }
  return false;
}
