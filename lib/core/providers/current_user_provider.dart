import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database.dart';
import '../services/auth_service.dart' show authStateProvider;
import 'database_provider.dart';

/// Garante que exista uma linha em `usuarios_local` para o usuário autenticado
/// (hoje simulado por [authStateProvider]) e devolve o id local (int) dele.
///
/// Fazendas, talhões e eventos referenciam esse id como FK — sem essa ponte
/// entre o login (mock) e o banco Drift, nenhuma escrita local seria possível.
final currentUsuarioLocalIdProvider = FutureProvider<int?>((ref) async {
  final usuario = ref.watch(authStateProvider).valueOrNull;
  if (usuario == null) return null;

  final db = await ref.watch(deFuloDatabaseProvider.future);
  final agora = DateTime.now().toUtc().toIso8601String();

  final existente = await (db.select(db.usuariosLocal)
        ..where((tbl) => tbl.email.equals(usuario.email)))
      .getSingleOrNull();

  if (existente != null) {
    await (db.update(db.usuariosLocal)..where((tbl) => tbl.id.equals(existente.id)))
        .write(
      UsuariosLocalCompanion(
        nome: Value(usuario.nome),
        perfil: Value(usuario.role.toUpperCase()),
        updatedAt: Value(agora),
      ),
    );
    return existente.id;
  }

  return db.into(db.usuariosLocal).insert(
    UsuariosLocalCompanion.insert(
      email: usuario.email,
      nome: usuario.nome,
      perfil: usuario.role.toUpperCase(),
      createdAt: agora,
      updatedAt: agora,
    ),
  );
});
