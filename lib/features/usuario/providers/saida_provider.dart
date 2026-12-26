import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/usuario/providers/conta_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final saidaProvider = Provider<Saida>(Saida.new);

/// Formas de sair que também apagam os dados guardados no aparelho.
class Saida {
  final Ref _ref;

  const Saida(this._ref);

  /// Sai e apaga do aparelho o banco da pessoa, inclusive o que não foi enviado.
  Future<void> sairELimpar() async {
    final auth = _ref.read(authStateProvider.notifier);
    final usuario = _ref.read(authStateProvider).valueOrNull;
    if (usuario == null) return;
    final db = await _ref.read(deFuloDatabaseProvider.future);
    await auth.logout(aoSair: () async {
      await db.close();
      await DeFuloDatabase.apagarDoUsuario(usuario.id);
    });
  }

  /// Exclui a conta no servidor e, só se ele aceitar, limpa o aparelho.
  Future<void> excluirConta() async {
    final usuario = _ref.read(authStateProvider).valueOrNull;
    if (usuario == null) return;
    await _ref.read(contaRepositoryProvider).excluir(usuario.id);
    await sairELimpar();
  }
}
