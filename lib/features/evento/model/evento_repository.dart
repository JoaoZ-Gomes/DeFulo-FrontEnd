import 'dart:convert';
import 'package:drift/drift.dart';
import '../../../core/database/database.dart';

// ============================================================================
// MODELO DE DOMÍNIO — EventoLocal
// ============================================================================

/// Modelo local de Evento de Manejo
class EventoLocal {
  final int? id; // Pode ser null inicialmente (offline)
  final int talhaoId;
  final String tipo; // 'PULVERIZACAO', 'ADUBACAO', 'IRRIGACAO', etc.
  final DateTime dataEvento;
  final String? descricao;
  final Map<String, dynamic>? dados; // JSON com dados específicos do evento
  final String status; // 'PENDENTE', 'EXECUTADO', 'CANCELADO'
  final String? responsavel;
  final String? fotoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  EventoLocal({
    this.id,
    required this.talhaoId,
    required this.tipo,
    required this.dataEvento,
    this.descricao,
    this.dados,
    this.status = 'PENDENTE',
    this.responsavel,
    this.fotoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory EventoLocal.fromRow(EventosManejosLocalData row) => EventoLocal(
        id: row.id,
        talhaoId: row.talhaoId,
        tipo: row.tipo,
        dataEvento: DateTime.parse(row.dataEvento),
        descricao: row.descricao,
        dados: row.dados != null ? jsonDecode(row.dados!) as Map<String, dynamic> : null,
        status: row.status,
        responsavel: row.responsavel,
        fotoUrl: row.fotoUrl,
        createdAt: DateTime.parse(row.createdAt),
        updatedAt: DateTime.parse(row.updatedAt),
      );
}

// ============================================================================
// REPOSITORY — Evento de Manejo (Local-First)
// ============================================================================

class EventoRepository {
  final DeFuloDatabase _db;

  EventoRepository(this._db);

  /// Stream reativo com os eventos de um talhão específico.
  Stream<List<EventoLocal>> watchPorTalhao(int talhaoId) {
    return (_db.select(_db.eventosManejosLocal)
          ..where((tbl) => tbl.talhaoId.equals(talhaoId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.dataEvento)]))
        .watch()
        .map((rows) => rows.map(EventoLocal.fromRow).toList());
  }

  /// Stream reativo com todos os eventos (todas as fazendas/talhões).
  Stream<List<EventoLocal>> watchTodos() {
    return (_db.select(_db.eventosManejosLocal)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.dataEvento)]))
        .watch()
        .map((rows) => rows.map(EventoLocal.fromRow).toList());
  }

  Future<EventoLocal?> buscarPorId(int id) async {
    final row = await (_db.select(_db.eventosManejosLocal)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : EventoLocal.fromRow(row);
  }

  /// Salva (cria ou atualiza) um evento de manejo. Retorna o id local.
  Future<int> salvar(EventoLocal evento) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final dadosJson = evento.dados != null ? jsonEncode(evento.dados) : null;

    if (evento.id == null) {
      return _db.into(_db.eventosManejosLocal).insert(
            EventosManejosLocalCompanion.insert(
              talhaoId: evento.talhaoId,
              tipo: evento.tipo,
              dataEvento: evento.dataEvento.toUtc().toIso8601String(),
              descricao: Value(evento.descricao),
              dados: Value(dadosJson),
              status: Value(evento.status),
              responsavel: Value(evento.responsavel),
              fotoUrl: Value(evento.fotoUrl),
              createdAt: agora,
              updatedAt: agora,
            ),
          );
    }

    await (_db.update(_db.eventosManejosLocal)..where((tbl) => tbl.id.equals(evento.id!))).write(
      EventosManejosLocalCompanion(
        tipo: Value(evento.tipo),
        dataEvento: Value(evento.dataEvento.toUtc().toIso8601String()),
        descricao: Value(evento.descricao),
        dados: Value(dadosJson),
        status: Value(evento.status),
        responsavel: Value(evento.responsavel),
        updatedAt: Value(agora),
      ),
    );
    return evento.id!;
  }

  /// Marca um evento como executado.
  Future<void> marcarComoExecutado(int id) async {
    await (_db.update(_db.eventosManejosLocal)..where((tbl) => tbl.id.equals(id))).write(
      EventosManejosLocalCompanion(
        status: const Value('EXECUTADO'),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ),
    );
  }

  Future<void> deletar(int id) async {
    await (_db.delete(_db.eventosManejosLocal)..where((tbl) => tbl.id.equals(id))).go();
  }
}
