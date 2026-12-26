import 'dart:convert';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio.dart';

void main() {
  prepararSqlite();
  final quando = DateTime(2026, 12, 20, 22, 30);
  late DeFuloDatabase db;
  late EventoRepository eventos;
  late int talhaoId;

  EventoLocal evento({int? id}) => EventoLocal(
        id: id,
        talhaoId: talhaoId,
        tipo: 'PLANTIO',
        dataEvento: quando,
        descricao: 'Linha norte',
        responsavel: 'Ana',
        dados: const {'quantidade': '2 sacos/ha'},
        createdAt: quando,
        updatedAt: quando,
      );

  setUp(() async {
    db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    eventos = EventoRepository(db);
    final fazendaId = await FazendaRepository(db).salvar(FazendaLocal(
        nome: 'Boa',
        areaTotal: 1,
        produtorId: 1,
        createdAt: quando,
        updatedAt: quando));
    talhaoId = await TalhaoRepository(db).salvar(TalhaoLocal(
        fazendaId: fazendaId,
        nome: '01',
        createdAt: quando,
        updatedAt: quando));
  });
  tearDown(() => db.close());

  test('a data volta na hora local, não em UTC', () async {
    await eventos.salvar(evento());
    final salvo = (await eventos.watchTodos().first).single;
    expect(salvo.dataEvento.isUtc, isFalse);
    expect(salvo.dataEvento, quando);
  });

  test('responsável, quantidade e status vão para o servidor', () async {
    final id = await eventos.salvar(evento());
    await eventos.salvar(evento(id: id));

    final enviados = (await db.getPendingItems())
        .where((item) => item.entityType == 'EVENTO')
        .map((item) => jsonDecode(item.payload) as Map<String, dynamic>);
    expect(enviados, hasLength(2));
    for (final payload in enviados) {
      expect(payload['responsavel'], 'Ana');
      expect(payload['quantidadeInformada'], '2 sacos/ha');
      expect(payload['status'], 'PENDENTE');
    }
  });

  test('marcar executado pode trocar a data planejada', () async {
    final id = await eventos.salvar(evento());
    final feito = DateTime(2026, 12, 22, 7);
    await eventos.marcarComoExecutado(id, em: feito);

    final salvo = (await eventos.watchTodos().first).single;
    expect(salvo.executado, isTrue);
    expect(salvo.dataEvento, feito);
    final enviado = jsonDecode((await db.getPendingItems()).last.payload)
        as Map<String, dynamic>;
    expect(enviado['data'], feito.toUtc().toIso8601String());
  });

  test('apagar responsável e quantidade manda vazio, que apaga no servidor',
      () async {
    final id = await eventos.salvar(evento());
    await eventos.salvar(EventoLocal(
      id: id,
      talhaoId: talhaoId,
      tipo: 'COLHEITA',
      dataEvento: quando,
      createdAt: quando,
      updatedAt: quando,
    ));

    final payload = jsonDecode((await db.getPendingItems()).last.payload)
        as Map<String, dynamic>;
    expect(payload['tipo'], 'COLHEITA');
    expect(payload['responsavel'], '');
    expect(payload['quantidadeInformada'], '');
  });
}
