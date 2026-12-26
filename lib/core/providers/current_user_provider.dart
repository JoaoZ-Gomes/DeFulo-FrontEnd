import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Garante que a pessoa conectada exista em `usuarios_local`, ligada ao id dela
/// no servidor, e devolve o id local. Fazendas referenciam esse id.
final currentUsuarioLocalIdProvider = FutureProvider<int?>((ref) async {
  // Só os dados pessoais: a sessão expirar não muda nada aqui.
  final dados = ref.watch(authStateProvider.select((auth) {
    final u = auth.valueOrNull;
    return u == null
        ? null
        : (id: u.id, nome: u.nome, email: u.email, perfil: u.perfil);
  }));
  if (dados == null) return null;

  final db = await ref.watch(deFuloDatabaseProvider.future);
  return registrarUsuarioLocal(
    db,
    Usuario(
        id: dados.id,
        nome: dados.nome,
        email: dados.email,
        perfil: dados.perfil),
  );
});

Future<int> registrarUsuarioLocal(DeFuloDatabase db, Usuario usuario) {
  final agora = DateTime.now().toUtc().toIso8601String();
  return db.transaction(() async {
    var idLocal = await db.idLocalDe('USUARIO', usuario.id);
    if (idLocal == null) {
      idLocal = await db.into(db.usuariosLocal).insert(
            UsuariosLocalCompanion.insert(
              email: usuario.email,
              nome: usuario.nome,
              perfil: usuario.perfil,
              createdAt: agora,
              updatedAt: agora,
            ),
          );
      await db.vincularIds('USUARIO', idLocal, usuario.id);
      return idLocal;
    }
    await (db.update(db.usuariosLocal)..where((t) => t.id.equals(idLocal!)))
        .write(
      UsuariosLocalCompanion(
        email: Value(usuario.email),
        nome: Value(usuario.nome),
        perfil: Value(usuario.perfil),
        updatedAt: Value(agora),
      ),
    );
    return idLocal;
  });
}
