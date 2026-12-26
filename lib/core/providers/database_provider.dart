import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Banco local (Drift) da pessoa conectada, compartilhado por todas as features.
///
/// Cada pessoa tem o próprio arquivo: num aparelho dividido, uma não vê os
/// dados da outra nem envia as alterações dela com o login errado.
final deFuloDatabaseProvider = FutureProvider<DeFuloDatabase>((ref) async {
  final usuarioId =
      ref.watch(authStateProvider.select((auth) => auth.valueOrNull?.id));
  if (usuarioId == null) throw StateError('Ninguém está conectado.');

  final db = await DeFuloDatabase.doUsuario(usuarioId);
  ref.onDispose(db.close);
  return db;
});
