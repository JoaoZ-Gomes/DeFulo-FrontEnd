import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Registra a causa das falhas de carregamento. As telas mostram só uma
/// mensagem simples, sem o erro técnico.
class RegistroDeFalhas extends ProviderObserver {
  const RegistroDeFalhas();

  void _registrar(final ProviderBase<Object?> provider, final Object erro,
          final StackTrace pilha) =>
      Logger().e('Falha em ${provider.name ?? provider.runtimeType}',
          error: erro, stackTrace: pilha);

  @override
  void providerDidFail(ProviderBase<Object?> provider, Object error,
          StackTrace stackTrace, ProviderContainer container) =>
      _registrar(provider, error, stackTrace);

  /// Providers assíncronos não "falham": passam a guardar um AsyncError.
  @override
  void didUpdateProvider(ProviderBase<Object?> provider, Object? previousValue,
      Object? newValue, ProviderContainer container) {
    if (newValue is AsyncError) {
      _registrar(provider, newValue.error, newValue.stackTrace);
    }
  }
}
