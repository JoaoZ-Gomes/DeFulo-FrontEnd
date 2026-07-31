import 'package:drift/drift.dart';
import '../../../core/database/database.dart';

// ============================================================================
// MODELO DE DOMÍNIO — TalhaoLocal
// ============================================================================

/// Modelo local de Talhão
class TalhaoLocal {
  final int? id; // Pode ser null inicialmente (offline)
  final int fazendaId;
  final String nome;
  final double? area;
  final String? culturaAtual;
  final String? status; // 'ATIVO', 'INATIVO', 'PREPARACAO'
  final double? umidadeSolo;
  final double? temperatura;
  final DateTime? dataUltimoEvento;
  final DateTime createdAt;
  final DateTime updatedAt;

  TalhaoLocal({
    this.id,
    required this.fazendaId,
    required this.nome,
    this.area,
    this.culturaAtual,
    this.status,
    this.umidadeSolo,
    this.temperatura,
    this.dataUltimoEvento,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TalhaoLocal.fromRow(TalhoesLocalData row) => TalhaoLocal(
        id: row.id,
        fazendaId: row.fazendaId,
        nome: row.nome,
        area: row.area,
        culturaAtual: row.culturaAtual,
        status: row.status,
        umidadeSolo: row.umidadeSolo,
        temperatura: row.temperatura,
        dataUltimoEvento:
            row.dataUltimoEvento != null ? DateTime.parse(row.dataUltimoEvento!) : null,
        createdAt: DateTime.parse(row.createdAt),
        updatedAt: DateTime.parse(row.updatedAt),
      );
}

// ============================================================================
// REPOSITORY — Talhão (Local-First)
// ============================================================================

class TalhaoRepository {
  final DeFuloDatabase _db;

  TalhaoRepository(this._db);

  /// Stream reativo com todos os talhões de uma fazenda.
  Stream<List<TalhaoLocal>> watchPorFazenda(int fazendaId) {
    return (_db.select(_db.talhoesLocal)
          ..where((tbl) => tbl.fazendaId.equals(fazendaId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch()
        .map((rows) => rows.map(TalhaoLocal.fromRow).toList());
  }

  /// Stream reativo com todos os talhões cadastrados (todas as fazendas).
  Stream<List<TalhaoLocal>> watchTodos() {
    return (_db.select(_db.talhoesLocal)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch()
        .map((rows) => rows.map(TalhaoLocal.fromRow).toList());
  }

  Future<TalhaoLocal?> buscarPorId(int id) async {
    final row = await (_db.select(_db.talhoesLocal)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : TalhaoLocal.fromRow(row);
  }

  /// Salva (cria ou atualiza) um talhão. Retorna o id local.
  Future<int> salvar(TalhaoLocal talhao) async {
    final agora = DateTime.now().toUtc().toIso8601String();

    if (talhao.id == null) {
      return _db.into(_db.talhoesLocal).insert(
            TalhoesLocalCompanion.insert(
              fazendaId: talhao.fazendaId,
              nome: talhao.nome,
              area: Value(talhao.area),
              culturaAtual: Value(talhao.culturaAtual),
              status: Value(talhao.status ?? 'ATIVO'),
              umidadeSolo: Value(talhao.umidadeSolo),
              temperatura: Value(talhao.temperatura),
              createdAt: agora,
              updatedAt: agora,
            ),
          );
    }

    await (_db.update(_db.talhoesLocal)..where((tbl) => tbl.id.equals(talhao.id!))).write(
      TalhoesLocalCompanion(
        nome: Value(talhao.nome),
        area: Value(talhao.area),
        culturaAtual: Value(talhao.culturaAtual),
        status: Value(talhao.status),
        umidadeSolo: Value(talhao.umidadeSolo),
        temperatura: Value(talhao.temperatura),
        updatedAt: Value(agora),
      ),
    );
    return talhao.id!;
  }

  /// Remove um talhão e, por integridade, seus eventos de manejo.
  Future<void> deletar(int id) async {
    await (_db.delete(_db.eventosManejosLocal)..where((tbl) => tbl.talhaoId.equals(id))).go();
    await (_db.delete(_db.talhoesLocal)..where((tbl) => tbl.id.equals(id))).go();
  }
}
