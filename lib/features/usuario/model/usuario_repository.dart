import 'package:drift/drift.dart';
import '../../../core/database/database.dart';
import '../../../core/repository/offline_first_repository.dart';

/// Modelo local de Usuário
class UsuarioLocal {
  final int id;
  final String email;
  final String nome;
  final String perfil;
  final String cpf;
  final String? telefone;
  final DateTime createdAt;
  final DateTime updatedAt;

  UsuarioLocal({
    required this.id,
    required this.email,
    required this.nome,
    required this.perfil,
    required this.cpf,
    this.telefone,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'email': email,
    'nome': nome,
    'perfil': perfil,
    'cpf': cpf,
    'telefone': telefone,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UsuarioLocal.fromMap(Map<String, dynamic> map) => UsuarioLocal(
    id: map['id'] as int,
    email: map['email'] as String,
    nome: map['nome'] as String,
    perfil: map['perfil'] as String,
    cpf: map['cpf'] as String? ?? '',
    telefone: map['telefone'] as String?,
    createdAt: DateTime.parse(map['createdAt'] as String),
    updatedAt: DateTime.parse(map['updatedAt'] as String),
  );

  factory UsuarioLocal.fromRow(UsuariosLocalData row) => UsuarioLocal(
    id: row.id,
    email: row.email,
    nome: row.nome,
    perfil: row.perfil,
    cpf: row.cpf ?? '',
    telefone: row.telefone,
    createdAt: DateTime.parse(row.createdAt),
    updatedAt: DateTime.parse(row.updatedAt),
  );
}

/// Repositório offline-first para Usuários
class UsuarioRepository extends OfflineFirstRepository<UsuarioLocal, int> {
  final DeFuloDatabase db;

  UsuarioRepository(this.db);

  @override
  Future<UsuarioLocal> save(UsuarioLocal entity) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    await db.into(db.usuariosLocal).insertOnConflictUpdate(
      UsuariosLocalCompanion(
        id: Value(entity.id),
        email: Value(entity.email),
        nome: Value(entity.nome),
        perfil: Value(entity.perfil),
        cpf: Value(entity.cpf),
        telefone: Value(entity.telefone),
        createdAt: Value(entity.createdAt.toUtc().toIso8601String()),
        updatedAt: Value(agora),
      ),
    );
    return entity;
  }

  @override
  Future<UsuarioLocal?> findById(int id) async {
    final row = await (db.select(db.usuariosLocal)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    return row != null ? UsuarioLocal.fromRow(row) : null;
  }

  @override
  Future<List<UsuarioLocal>> findAll() async {
    final rows = await db.select(db.usuariosLocal).get();
    return rows.map(UsuarioLocal.fromRow).toList();
  }

  @override
  Future<void> delete(int id) async {
    await (db.delete(db.usuariosLocal)..where((tbl) => tbl.id.equals(id))).go();
  }

  @override
  Future<void> syncPendingItems() async {
    // Sincronização de usuário é feita via auth/pull
  }

  @override
  Map<String, dynamic> entityToJson(UsuarioLocal entity) {
    return entity.toMap();
  }

  @override
  UsuarioLocal jsonToEntity(Map<String, dynamic> json) {
    return UsuarioLocal.fromMap(json);
  }

  /// Encontrar usuário por email
  Future<UsuarioLocal?> findByEmail(String email) async {
    final row = await (db.select(db.usuariosLocal)..where((tbl) => tbl.email.equals(email))).getSingleOrNull();
    return row != null ? UsuarioLocal.fromRow(row) : null;
  }

  /// Encontrar usuários por perfil
  Future<List<UsuarioLocal>> findByPerfil(String perfil) async {
    final rows = await (db.select(db.usuariosLocal)..where((tbl) => tbl.perfil.equals(perfil))).get();
    return rows.map(UsuarioLocal.fromRow).toList();
  }
}

