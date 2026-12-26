import 'package:defulo/core/services/auth_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cliente HTTP da API: envia o token e o renova quando vence.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 15),
  ));
  dio.interceptors.add(
    TokenInterceptor(dio, () => ref.read(authStateProvider.notifier)),
  );
  return dio;
});

class TokenInterceptor extends Interceptor {
  static const _repetida = 'repetida';

  final Dio _dio;
  final AuthStateNotifier Function() _auth;

  TokenInterceptor(this._dio, this._auth);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // O servidor recusa token vencido até em rota pública.
    if (options.path.endsWith('/api/health')) return handler.next(options);
    try {
      options.headers['Authorization'] =
          'Bearer ${await _auth().tokenValido()}';
      handler.next(options);
    } on DioException catch (e) {
      handler.reject(e);
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    // Relógio do aparelho errado: o token parecia válido, mas já tinha vencido.
    if (err.response?.statusCode != 401 || options.extra[_repetida] == true) {
      return handler.next(err);
    }
    options.extra[_repetida] = true;
    try {
      await _auth().renovar();
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(err);
    }
  }
}
