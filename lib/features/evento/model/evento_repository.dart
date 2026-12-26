import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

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

  /// Gasto total, em reais.
  final double? custo;

  /// Null se foi registrado sem safra aberta. O repositório define ao criar.
  final int? safraId;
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
    this.custo,
    this.safraId,
    this.fotoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Quantidade como a pessoa escreveu (ex.: "20mm").
  String? get quantidade => dados?['quantidade']?.toString();

  /// Produtos aplicados; só em pulverização, e null nas antigas.
  Aplicacao? get aplicacao {
    final json = dados?['aplicacao'];
    return tipo == 'PULVERIZACAO' && json is Map<String, dynamic>
        ? Aplicacao.fromJson(json)
        : null;
  }

  bool get executado => status == 'EXECUTADO';

  factory EventoLocal.fromRow(EventosManejosLocalData row) => EventoLocal(
        id: row.id,
        talhaoId: row.talhaoId,
        tipo: row.tipo,
        dataEvento: DateTime.parse(row.dataEvento).toLocal(),
        descricao: row.descricao,
        dados: row.dados != null
            ? jsonDecode(row.dados!) as Map<String, dynamic>
            : null,
        status: row.status,
        responsavel: row.responsavel,
        custo: row.custo,
        safraId: row.safraId,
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
  final Uuid _uuid = const Uuid();

  EventoRepository(this._db);

  /// Stream reativo com os eventos de um talhão específico.
  Stream<List<EventoLocal>> watchPorTalhao(int talhaoId) {
    return (_db.select(_db.eventosManejosLocal)
          ..where((tbl) => tbl.talhaoId.equals(talhaoId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.dataEvento)]))
        .watch()
        .map((rows) => rows.map(EventoLocal.fromRow).toList());
  }

  /// Eventos de um talhão neste momento.
  Future<List<EventoLocal>> listarPorTalhao(int talhaoId) async {
    final linhas = await (_db.select(_db.eventosManejosLocal)
          ..where((tbl) => tbl.talhaoId.equals(talhaoId)))
        .get();
    return linhas.map(EventoLocal.fromRow).toList();
  }

  /// Stream reativo com todos os eventos (todas as fazendas/talhões).
  Stream<List<EventoLocal>> watchTodos() {
    return (_db.select(_db.eventosManejosLocal)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.dataEvento)]))
        .watch()
        .map((rows) => rows.map(EventoLocal.fromRow).toList());
  }

  /// Salva (cria ou atualiza) um evento de manejo e enfileira para sync em transação.
  Future<int> salvar(EventoLocal evento) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final dadosJson = evento.dados != null ? jsonEncode(evento.dados) : null;
    final localUuid = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      int localId;
      String operation;
      Map<String, dynamic> payload;

      if (evento.id == null) {
        operation = 'CREATE';
        final safraId = await _db.safraAbertaDe(evento.talhaoId);
        localId = await _db.into(_db.eventosManejosLocal).insert(
              EventosManejosLocalCompanion.insert(
                talhaoId: evento.talhaoId,
                tipo: evento.tipo,
                dataEvento: evento.dataEvento.toUtc().toIso8601String(),
                descricao: Value(evento.descricao),
                dados: Value(dadosJson),
                status: Value(evento.status),
                responsavel: Value(evento.responsavel),
                custo: Value(evento.custo),
                safraId: Value(safraId),
                fotoUrl: Value(evento.fotoUrl),
                createdAt: agora,
                updatedAt: agora,
              ),
            );

        payload = {
          'localDbId': localId,
          'talhaoId': evento.talhaoId,
          'nome': evento.tipo, // Mapeado como nome/tipo no backend
          'tipo': evento.tipo,
          'data': evento.dataEvento.toUtc().toIso8601String(),
          'descricao': evento.descricao,
          'status': evento.status,
          'responsavel': evento.responsavel,
          'quantidadeInformada': evento.quantidade,
          'aplicacao': evento.aplicacao?.toJson(),
          'custo': evento.custo,
          'safraId': safraId,
          'createdAt': agora,
        };
      } else {
        operation = 'UPDATE';
        localId = evento.id!;
        await (_db.update(_db.eventosManejosLocal)
              ..where((tbl) => tbl.id.equals(localId)))
            .write(
          EventosManejosLocalCompanion(
            tipo: Value(evento.tipo),
            dataEvento: Value(evento.dataEvento.toUtc().toIso8601String()),
            descricao: Value(evento.descricao),
            dados: Value(dadosJson),
            status: Value(evento.status),
            responsavel: Value(evento.responsavel),
            custo: Value(evento.custo),
            updatedAt: Value(agora),
          ),
        );

        payload = {
          'id': localId,
          'talhaoId': evento.talhaoId,
          'nome': evento.tipo,
          'tipo': evento.tipo,
          'data': evento.dataEvento.toUtc().toIso8601String(),
          'descricao': evento.descricao,
          'status': evento.status,
          // Vazio apaga no servidor; nulo seria ignorado.
          'responsavel': evento.responsavel ?? '',
          'quantidadeInformada': evento.quantidade ?? '',
          'aplicacao': evento.aplicacao?.toJson(),
          // Zero apaga no servidor.
          'custo': evento.custo ?? 0,
          'updatedAt': agora,
        };
      }

      final payloadJson = jsonEncode(payload);
      final checksum = sha256.convert(utf8.encode(payloadJson)).toString();

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('EVENTO'),
              entityIdLocal: Value(localUuid),
              operation: Value(operation),
              payload: Value(payloadJson),
              status: const Value('PENDING'),
              checksum: Value(checksum),
              originDevice: Value(deviceId),
              createdAt: Value(agora),
            ),
          );

      return localId;
    });
  }

  /// Marca um evento como executado e enfileira UPDATE para sync.
  /// [em] troca a data planejada pelo dia em que ele foi feito.
  Future<void> marcarComoExecutado(int id, {DateTime? em}) async {
    final data = em?.toUtc().toIso8601String();
    final agora = DateTime.now().toUtc().toIso8601String();
    final localUuid = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      await (_db.update(_db.eventosManejosLocal)
            ..where((tbl) => tbl.id.equals(id)))
          .write(
        EventosManejosLocalCompanion(
          status: const Value('EXECUTADO'),
          dataEvento: Value.absentIfNull(data),
          updatedAt: Value(agora),
        ),
      );

      final payloadJson = jsonEncode({
        'id': id,
        'status': 'EXECUTADO',
        if (data != null) 'data': data,
        'updatedAt': agora,
      });
      final checksum = sha256.convert(utf8.encode(payloadJson)).toString();

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('EVENTO'),
              entityIdLocal: Value(localUuid),
              operation: const Value('UPDATE'),
              payload: Value(payloadJson),
              status: const Value('PENDING'),
              checksum: Value(checksum),
              originDevice: Value(deviceId),
              createdAt: Value(agora),
            ),
          );
    });
  }

  /// Remove um evento e enfileira DELETE no sync.
  Future<void> deletar(int id) async {
    final agora = DateTime.now().toUtc().toIso8601String();
    final localUuid = _uuid.v4();
    final deviceId = await _db.getDeviceId();

    return _db.transaction(() async {
      await (_db.delete(_db.eventosManejosLocal)
            ..where((tbl) => tbl.id.equals(id)))
          .go();

      final payloadJson = jsonEncode({'id': id});
      final checksum = sha256.convert(utf8.encode(payloadJson)).toString();

      await _db.into(_db.syncQueue).insert(
            SyncQueueCompanion(
              entityType: const Value('EVENTO'),
              entityIdLocal: Value(localUuid),
              operation: const Value('DELETE'),
              payload: Value(payloadJson),
              status: const Value('PENDING'),
              checksum: Value(checksum),
              originDevice: Value(deviceId),
              createdAt: Value(agora),
            ),
          );
    });
  }
}
