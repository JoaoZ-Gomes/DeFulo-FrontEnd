import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/sync/engine/sync_engine.dart';
import 'package:defulo/core/sync/sync_providers.dart';
import 'package:defulo/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sincroniza a pedido da pessoa e avisa como terminou. Se a sessão expirou,
/// abre o login.
Future<void> sincronizarAgora(BuildContext context, WidgetRef ref) async {
  bool expirou() =>
      ref.read(authStateProvider).valueOrNull?.sessaoExpirada ?? false;

  SyncEngineState? resultado;
  if (!expirou()) {
    try {
      final service = await ref.read(sincronizacaoProvider.future);
      resultado = await service.syncNow();
    } catch (_) {
      resultado = SyncEngineState.error;
    }
    if (!context.mounted) return;
  }

  if (expirou()) {
    final email = ref.read(authStateProvider).valueOrNull?.email;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(email: email)),
    );
    return;
  }

  final mensagem = switch (resultado) {
    SyncEngineState.done => 'Tudo sincronizado.',
    SyncEngineState.offline =>
      'Sem conexão com o servidor. Seus dados estão salvos no aparelho.',
    _ =>
      'Parte dos dados não foi sincronizada. Veja o motivo em Status do Campo.',
  };
  ScaffoldMessenger.maybeOf(context)
      ?.showSnackBar(SnackBar(content: Text(mensagem)));
}
