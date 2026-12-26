import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:defulo/core/connectivity/connectivity_service.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/current_user_provider.dart';
import 'package:defulo/core/repository/exclusao_recusada.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/sync/engine/sync_engine.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:defulo/features/inspecao/model/laudo.dart';
import 'package:defulo/features/inspecao/repository/inspecao_repository.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/model/safra_repository.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/open.dart';

class _SempreOnline extends Fake implements ConnectivityService {
  @override
  bool get isOnline => true;
  @override
  bool shouldAlertUserAboutInstability() => false;
}

/// Servidor de mentira: guarda o que recebeu e responde no formato da API.
class _Servidor implements HttpClientAdapter {
  final List<Map<String, dynamic>> recebidos = [];
  List<Map<String, dynamic>> pull = [];
  String? erro;

  /// Se informado, só este tipo recebe o [erro].
  String? tipoComErro;
  bool foraDoAr = false;
  int _proximoId = 500;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (options.path.contains('/sync/push')) {
      if (foraDoAr) {
        throw DioException(
            requestOptions: options, type: DioExceptionType.connectionError);
      }
      final item =
          (options.data['items'] as List).single as Map<String, dynamic>;
      recebidos.add(item);
      final erro = tipoComErro == null || tipoComErro == item['entityType']
          ? this.erro
          : null;
      return _json({
        'items': [
          {
            'localId': item['localId'],
            'status': erro == null ? 'SUCCESS' : 'ERROR',
            'remoteId': erro == null && item['operation'] == 'CREATE'
                ? _proximoId++
                : null,
            'errorMessage': erro,
          }
        ]
      });
    }
    if (options.path.contains('/sync/pull')) {
      final itens = pull;
      pull = [];
      return _json({'items': itens, 'serverTimestamp': '2026-03-10T12:00:00Z'});
    }
    return _json({'lastSyncStatus': 'DONE'});
  }

  ResponseBody _json(Object corpo) => ResponseBody.fromString(
        jsonEncode(corpo),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType]
        },
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  open.overrideFor(OperatingSystem.linux, () {
    for (final nome in ['libsqlite3.so', 'libsqlite3.so.0']) {
      try {
        return DynamicLibrary.open(nome);
      } catch (_) {
        // tenta o próximo nome
      }
    }
    throw StateError(
        'Instale o SQLite para rodar os testes: ${Platform.version}');
  });

  late DeFuloDatabase db;
  late _Servidor servidor;
  late SyncEngine engine;
  final agora = DateTime.utc(2026, 3, 10);

  setUp(() async {
    db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    servidor = _Servidor();
    engine = SyncEngine(
      db: db,
      dio: Dio()..httpClientAdapter = servidor,
      connectivityService: _SempreOnline(),
      baseUrl: 'http://servidor',
    );
    // Usuário local 1 é o usuário 77 no servidor.
    await db.vincularIds('USUARIO', 1, 77);
  });

  tearDown(() async {
    await engine.dispose();
    await db.close();
  });

  FazendaLocal fazenda({int? id, String nome = 'Boa Vista'}) => FazendaLocal(
        id: id,
        nome: nome,
        localizacao: 'Estrada 1',
        areaTotal: 10,
        produtorId: 1,
        createdAt: agora,
        updatedAt: agora,
      );

  Map<String, dynamic> payload(int i) =>
      servidor.recebidos[i]['payload'] as Map<String, dynamic>;

  test('edição e exclusão usam o id do servidor, não o local', () async {
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda());
    await engine.startSync();
    expect(payload(0)['produtorId'], 77);

    await repo.salvar(fazenda(id: id, nome: 'Editada'));
    await engine.startSync();
    await repo.deletar(id);
    await engine.startSync();

    expect(servidor.recebidos.map((i) => i['operation']),
        ['CREATE', 'UPDATE', 'DELETE']);
    expect(id, isNot(500));
    expect(payload(1)['id'], 500);
    expect(payload(2)['id'], 500);
    expect(await db.getPendingItems(), isEmpty);
  });

  test('talhão e evento apontam para os pais pelo id do servidor', () async {
    final fazendaId = await FazendaRepository(db).salvar(fazenda());
    final talhaoId = await TalhaoRepository(db).salvar(TalhaoLocal(
        fazendaId: fazendaId,
        nome: '01',
        area: 5,
        createdAt: agora,
        updatedAt: agora));
    await EventoRepository(db).salvar(EventoLocal(
        talhaoId: talhaoId,
        tipo: 'PULVERIZACAO',
        dataEvento: agora,
        createdAt: agora,
        updatedAt: agora));

    await engine.startSync();

    expect(payload(1)['fazendaId'], 500);
    expect(payload(2)['talhaoId'], 501);
    expect(payload(2)['tipo'], 'APLICACAO');
  });

  test('erro do servidor fica registrado e não vira sucesso', () async {
    servidor.erro = 'Nome repetido';
    await FazendaRepository(db).salvar(fazenda());

    await engine.startSync();

    final item = (await db.getPendingItems()).single;
    expect(item.status, 'ERROR');
    expect(item.errorMessage, 'Nome repetido');
  });

  test('registro excluído antes de chegar ao servidor não é enviado depois',
      () async {
    final repo = FazendaRepository(db);
    servidor.erro = 'Nome repetido';
    final id = await repo.salvar(fazenda());
    await engine.startSync();
    await repo.deletar(id);
    await engine.startSync();
    servidor.erro = null;
    servidor.recebidos.clear();

    await engine.startSync();

    expect(servidor.recebidos, isEmpty);
    expect(await db.getPendingItems(), isEmpty);
  });

  test('pull atualiza a linha certa, sem duplicar nem apagar dados locais',
      () async {
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda());
    await engine.startSync();

    servidor.pull = [
      _item('FAZENDA', 500,
          {'nome': 'Do servidor', 'areaTotal': 20, 'produtorId': 77}),
      _item('FAZENDA', id, {'nome': 'Outra', 'areaTotal': 1, 'produtorId': 77}),
      _item('TALHAO', 9, {'numero': '07', 'area': 2, 'fazendaId': 500}),
    ];
    await engine.startSync();

    final linhas = await db.select(db.fazendasLocal).get();
    expect(linhas, hasLength(2));
    final minha = linhas.singleWhere((f) => f.id == id);
    expect(minha.nome, 'Do servidor');
    expect(minha.localizacao, 'Estrada 1');
    expect(minha.produtorId, 1);
    expect((await db.select(db.talhoesLocal).get()).single.fazendaId, id);

    servidor.pull = [_item('FAZENDA', 500, {}, operacao: 'DELETE')];
    await engine.startSync();
    expect((await db.select(db.fazendasLocal).get()).single.nome, 'Outra');
  });

  test('inspeção recebida duas vezes não duplica', () async {
    await db.vincularIds('FAZENDA', 3, 30);
    await db.vincularIds('TALHAO', 4, 40);
    for (final nivel in ['BAIXO', 'ALTO']) {
      servidor.pull = [
        _item('INSPECAO_FITOSSANITARIA', 8, {
          'fazendaId': 30,
          'talhaoId': 40,
          'estagioFenologico': 'ENCHIMENTO_GRAOS',
          'nivelInfestacao': nivel,
          'pragas': '["Trips"]',
        }),
      ];
      await engine.startSync();
    }

    final laudo = (await db.select(db.inspecoesCampoLocal).get()).single;
    expect(laudo.nivelInfestacao, 'ALTO');
    expect(laudo.estagioFenologico, 'ENCHIMENTOGRAOS');
    expect(laudo.talhaoId, 4);
    expect(laudo.pragas, '["Trips"]');
  });

  test('laudo envia o conteúdo da foto e volta com o responsável', () async {
    final pasta = Directory.systemTemp.createTempSync('defulo_foto');
    addTearDown(() => pasta.deleteSync(recursive: true));
    final foto = File('${pasta.path}/foto.jpg')..writeAsBytesSync([1, 2, 3]);
    await db.vincularIds('FAZENDA', 3, 30);
    await db.vincularIds('TALHAO', 4, 40);
    final agora = DateTime.now();
    await InspecaoRepository(db).salvarInspecao(InspecaoLocal(
      fazendaId: 3,
      talhaoId: 4,
      estagioFenologico: EstagioFenologico.vegetativo,
      nivelInfestacao: NivelInfestacao.ausente,
      latitude: '-11.3',
      longitude: '-41.8',
      fotoPathLocal: foto.path,
      createdAt: agora,
      updatedAt: agora,
    ));
    // A foto não ocupa a fila, só o caminho dela.
    expect(
        (await db.getPendingItems()).single.payload, isNot(contains('Base64')));
    servidor.pull = [
      _item('INSPECAO_FITOSSANITARIA', 500, {
        'fazendaId': 30,
        'talhaoId': 40,
        'estagioFenologico': 'VEGETATIVO',
        'nivelInfestacao': 'AUSENTE',
        'latitude': '-11.3',
        'longitude': '-41.8',
        'fotoUrl': '/api/files/inspecoes/x.jpg',
        'responsavelNome': 'Ana',
        'amostragens': [
          {
            'praga': 'Trips',
            'unidade': 'por folha',
            'contagens': [1, 2.5],
            'nivelDeControle': 2,
          }
        ],
        'responsavelCrea': 'BA-1',
      }),
    ];
    await engine.startSync();

    final enviado = servidor.recebidos.single['payload'] as Map;
    expect(enviado['fotoBase64'], base64Encode([1, 2, 3]));
    expect(enviado, isNot(contains('fotoPathLocal')));
    expect(enviado['latitude'], '-11.3');
    final laudo = (await db.select(db.inspecoesCampoLocal).get()).single;
    expect(laudo.fotoPathLocal, foto.path);
    expect(laudo.fotoUrl, '/api/files/inspecoes/x.jpg');
    expect(laudo.responsavelCrea, 'BA-1');
    expect(laudo.contagens.single.media, 1.75);
  });

  SafraLocal safra() => SafraLocal(
      talhaoId: 4,
      cultura: 'Soja',
      dataPlantio: DateTime(2026, 10, 20),
      areaHa: 5);
  EventoLocal capina() => EventoLocal(
      talhaoId: 4,
      tipo: 'CAPINA',
      dataEvento: DateTime(2026, 11),
      custo: 80,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026));

  test('evento novo vai com o id da safra no servidor', () async {
    await db.vincularIds('TALHAO', 4, 40);
    await SafraRepository(db).salvar(safra());
    await EventoRepository(db).salvar(capina());
    await engine.startSync();

    final [enviada, evento] =
        servidor.recebidos.map((i) => i['payload'] as Map).toList();
    expect(enviada['dataPlantio'], '2026-10-20');
    expect(enviada['talhaoId'], 40);
    expect(evento['safraId'], 500);
    expect(evento['custo'], 80);
  });

  test('excluir a safra recusada libera os eventos dela', () async {
    await db.vincularIds('TALHAO', 4, 40);
    final safras = SafraRepository(db);
    final id = await safras.salvar(safra());
    await EventoRepository(db).salvar(capina());
    servidor
      ..erro = 'Este talhão já tem uma safra aberta.'
      ..tipoComErro = 'SAFRA';
    await engine.startSync();
    // O evento espera a safra: ainda não foi ao servidor.
    expect(servidor.recebidos, hasLength(1));

    await safras.deletar(id);
    await engine.startSync();
    final evento = servidor.recebidos
        .singleWhere((i) => i['entityType'] == 'EVENTO')['payload'] as Map;
    expect(evento['safraId'], isNull);
    expect(await db.getPendingItems(), isEmpty);
  });

  test('safra do servidor chega com os eventos e solta ao ser excluída',
      () async {
    await db.vincularIds('TALHAO', 4, 40);
    servidor.pull = [
      _item('SAFRA', 7, {
        'talhaoId': 40,
        'cultura': 'Milho',
        'cultivar': null,
        'dataPlantio': '2026-10-20',
        'areaHa': 5,
        'encerradaEm': '2027-02-20',
        'producaoKg': 30000,
      }),
      _item('EVENTO', 8, {
        'talhaoId': 40,
        'tipo': 'CAPINA',
        'data': '2026-11-01T12:00:00Z',
        'safraId': 7,
        'custo': 99.9,
      }),
    ];
    await engine.startSync();
    final recebida =
        SafraLocal.fromRow((await db.select(db.safrasLocal).get()).single);
    expect(recebida.produtividade, 100);
    var evento = (await db.select(db.eventosManejosLocal).get()).single;
    expect(evento.safraId, recebida.id);
    expect(evento.custo, 99.9);

    servidor.pull = [_item('SAFRA', 7, {}, operacao: 'DELETE')];
    await engine.startSync();
    evento = (await db.select(db.eventosManejosLocal).get()).single;
    expect(evento.safraId, isNull);
    expect(await db.select(db.safrasLocal).get(), isEmpty);
  });

  test('não faz pull quando o envio falhou por falta de rede', () async {
    await FazendaRepository(db).salvar(fazenda());
    await (db.update(db.syncQueue))
        .write(const SyncQueueCompanion(retryCount: Value(3)));
    servidor
      ..foraDoAr = true
      ..pull = [
        _item('FAZENDA', 500, {'nome': 'X', 'produtorId': 77})
      ];

    await engine.startSync();

    expect(await db.select(db.fazendasLocal).get(), hasLength(1));
    expect(await db.getPendingItems(), hasLength(1));
  });

  test('sem rede, para na primeira falha e guarda a fila', () async {
    servidor.foraDoAr = true;
    final repo = FazendaRepository(db);
    await repo.salvar(fazenda());
    await repo.salvar(fazenda(nome: 'Outra'));

    expect(await engine.startSync().timeout(const Duration(seconds: 5)),
        SyncEngineState.offline);
    expect((await db.getPendingItems()).map((i) => i.status),
        ['PENDING', 'PENDING']);

    servidor.foraDoAr = false;
    expect(await engine.startSync(), SyncEngineState.done);
    expect(await db.getPendingItems(), isEmpty);
  });

  test('cadastro recusado é aceito depois de corrigido', () async {
    final repo = FazendaRepository(db);
    servidor.erro = 'Nome repetido';
    final id = await repo.salvar(fazenda());
    await engine.startSync();

    servidor
      ..erro = null
      ..recebidos.clear();
    await repo.salvar(fazenda(id: id, nome: 'Corrigida'));
    await engine.startSync();

    expect(servidor.recebidos.first['operation'], 'CREATE');
    expect(payload(0)['nome'], 'Corrigida');
    expect(payload(0).containsKey('id'), isFalse);
    expect(await db.getPendingItems(), isEmpty);
  });

  test('edição recusada não desfaz a que foi salva depois', () async {
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda());
    await engine.startSync();
    servidor.erro = 'Nome repetido';
    await repo.salvar(fazenda(id: id, nome: 'Repetida'));
    await engine.startSync();

    servidor
      ..erro = null
      ..recebidos.clear();
    await repo.salvar(fazenda(id: id, nome: 'Final'));
    await engine.startSync();

    expect(servidor.recebidos, hasLength(1));
    expect(payload(0)['nome'], 'Final');
    expect(payload(0)['id'], 500);
    expect(await db.getPendingItems(), isEmpty);
  });

  test('pull não sobrescreve edição que ainda não foi aceita', () async {
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda());
    await engine.startSync();
    final cursor = await db.getLastSyncTimestamp();
    await db.setLastSyncTimestamp(DateTime.utc(2020));

    final doServidor =
        _item('FAZENDA', 500, {'nome': 'Antiga', 'produtorId': 77});
    servidor
      ..erro = 'Nome repetido'
      ..pull = [doServidor];
    await repo.salvar(fazenda(id: id, nome: 'Editada'));
    await engine.startSync();

    expect((await repo.watchPorId(id).first)!.nome, 'Editada');
    // A data não avança: o que foi pulado volta na próxima vez.
    expect(await db.getLastSyncTimestamp(), DateTime.utc(2020));

    servidor
      ..erro = null
      ..pull = [
        _item('FAZENDA', 500, {'nome': 'Editada', 'produtorId': 77})
      ];
    expect(await engine.startSync(), SyncEngineState.done);
    expect(await db.getLastSyncTimestamp(), cursor);
  });

  test('exclusão recusada traz o registro de volta', () async {
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda());
    await engine.startSync();
    await repo.deletar(id);
    servidor
      ..erro = 'Esta fazenda tem talhões.'
      ..pull = [
        _item('FAZENDA', 500, {'nome': 'Boa Vista', 'produtorId': 77})
      ];
    await engine.startSync();

    expect((await repo.watchTodas().first).single.nome, 'Boa Vista');
    expect((await db.watchRecusados().first).single.errorMessage,
        'Esta fazenda tem talhões.');

    // A exclusão não é tentada de novo sozinha.
    servidor
      ..erro = null
      ..recebidos.clear();
    await engine.startSync();
    expect(servidor.recebidos, isEmpty);
    expect(await db.getPendingItems(), isEmpty);
    expect(await repo.watchTodas().first, hasLength(1));
  });

  test('registro excluído no servidor não deixa edição presa na fila',
      () async {
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda());
    await engine.startSync();
    await repo.salvar(fazenda(id: id, nome: 'Editada'));
    servidor
      ..erro = 'Fazenda não encontrada'
      ..pull = [_item('FAZENDA', 500, {}, operacao: 'DELETE')];
    await engine.startSync();

    expect(await db.select(db.fazendasLocal).get(), isEmpty);
    expect(await db.getPendingItems(), isEmpty);
  });

  test('a fila não guarda o que já foi enviado', () async {
    await FazendaRepository(db).salvar(fazenda());
    await engine.startSync();
    expect(await db.select(db.syncQueue).get(), isEmpty);
  });

  test('item recusado conta como não enviado, com o motivo', () async {
    servidor.erro = 'Nome repetido';
    await FazendaRepository(db).salvar(fazenda());
    expect(await engine.startSync(), SyncEngineState.error);

    expect(await db.watchNaoEnviados().first, 1);
    expect(await db.watchPendentes().first, 0);
    expect(
        (await db.watchRecusados().first).single.errorMessage, 'Nome repetido');
  });

  test('fazenda de outro produtor não é atribuída a quem está conectado',
      () async {
    await db.desvincularIds('USUARIO', 1);
    await registrarUsuarioLocal(
        db,
        const Usuario(
            id: 77, nome: 'Bia', email: 'bia@teste.com', perfil: 'ENGENHEIRO'));
    // O id 1 no servidor não é o usuário local 1.
    servidor.pull = [
      _item('FAZENDA', 9, {
        'nome': 'Sol',
        'areaTotal': 3,
        'produtorId': 1,
        'produtorNome': 'Caio'
      }),
    ];
    await engine.startSync();

    final repo = FazendaRepository(db);
    final recebida = (await repo.watchTodas().first).single;
    expect(recebida.produtorNome, 'Caio');

    await repo.salvar(recebida.copyWith(nome: 'Sol 2'));
    await engine.startSync();
    expect(payload(0)['produtorId'], 1);
  });

  test('localização da fazenda vem do servidor e pode ser apagada', () async {
    final repo = FazendaRepository(db);
    final id = await repo.salvar(fazenda());
    await engine.startSync();
    Future<String?> receber(Map<String, Object?> extra) async {
      servidor.pull = [
        _item('FAZENDA', 500,
            {'nome': 'Boa', 'areaTotal': 1, 'produtorId': 77, ...extra}),
      ];
      await engine.startSync();
      return (await repo.watchPorId(id).first)!.localizacao;
    }

    expect(await receber({'localizacao': 'Estrada 2'}), 'Estrada 2');
    expect(await receber({'localizacao': null}), 'Estrada 2');
    expect(await receber({'localizacao': ''}), isNull);

    // Sem localização no aparelho, a edição manda vazio, que apaga lá também.
    final semLocal = (await repo.watchPorId(id).first)!;
    servidor.pull = [];
    await repo.salvar(semLocal.copyWith(nome: 'Boa 2'));
    await engine.startSync();
    expect(payload(1)['localizacao'], '');
  });

  test('talhão recebido sem a fazenda aparece com o nome dela', () async {
    servidor.pull = [
      _item('TALHAO', 4,
          {'numero': '07', 'area': 2, 'fazendaId': 9, 'fazendaNome': 'Sol'}),
    ];
    expect(await engine.startSync(), SyncEngineState.done);

    final talhao = (await TalhaoRepository(db).watchTodos().first).single;
    final dona = await FazendaRepository(db).watchPorId(talhao.fazendaId).first;
    expect(dona!.nome, 'Sol');
  });

  test('pull com item que não pôde ser gravado será baixado de novo', () async {
    servidor.pull = [
      _item('EVENTO', 4,
          {'tipo': 'PLANTIO', 'data': '2026-03-10T12:00:00Z', 'talhaoId': 999}),
    ];
    expect(await engine.startSync(), isNot(SyncEngineState.done));
    expect(await db.watchLastSyncTimestamp().first, isNull);

    expect(await engine.startSync(), SyncEngineState.done);
    expect(await db.watchLastSyncTimestamp().first, isNotNull);
  });

  test('evento recebido traz status, responsável e quantidade', () async {
    Map<String, dynamic> item(Map<String, dynamic> dados) =>
        _item('EVENTO', 4, {
          'tipo': 'PLANTIO',
          'data': '2026-03-10T12:00:00Z',
          'talhaoId': 4,
          ...dados,
        });
    servidor.pull = [
      _item('TALHAO', 4,
          {'numero': '07', 'area': 2, 'fazendaId': 9, 'fazendaNome': 'Sol'}),
      item({
        'status': 'PENDENTE',
        'responsavel': 'Ana',
        'quantidadeInformada': '20mm',
      }),
    ];
    expect(await engine.startSync(), SyncEngineState.done);
    Future<EventoLocal> recebido() async =>
        (await EventoRepository(db).watchTodos().first).single;
    expect((await recebido()).status, 'PENDENTE');

    // Servidor sem esses dados não apaga o que está no aparelho.
    servidor.pull = [
      item({'status': null, 'responsavel': null}),
    ];
    await engine.startSync();
    final evento = await recebido();
    expect(evento.status, 'PENDENTE');
    expect(evento.responsavel, 'Ana');
    expect(evento.quantidade, '20mm');

    // Vazio é valor apagado em outro aparelho.
    servidor.pull = [
      item({'responsavel': '', 'quantidadeInformada': ''}),
    ];
    await engine.startSync();
    expect((await recebido()).responsavel, isNull);
    expect((await recebido()).quantidade, isEmpty);
  });

  test('aplicação recebida mantém produtos, dose e carência', () async {
    servidor.pull = [
      _item('TALHAO', 4,
          {'numero': '07', 'area': 2, 'fazendaId': 9, 'fazendaNome': 'Sol'}),
      _item('EVENTO', 4, {
        'tipo': 'APLICACAO',
        'data': '2026-03-10T12:00:00Z',
        'talhaoId': 4,
        'aplicacao': {
          'produtos': [
            {'nome': 'A', 'dose': 1, 'unidade': 'L/ha', 'carenciaDias': 30}
          ],
          'alvo': null,
          'areaHa': 2,
          'volumeCalda': null,
        },
      }),
    ];
    expect(await engine.startSync(), SyncEngineState.done);
    final evento = (await EventoRepository(db).watchTodos().first).single;
    expect(evento.tipo, 'PULVERIZACAO');
    expect(evento.aplicacao!.produtos.single.dose, 1.0);
    expect(evento.aplicacao!.produtos.single.carenciaDias, 30);
    expect(evento.aplicacao!.areaHa, 2.0);
  });

  test('exclusão é recusada enquanto houver registros ligados', () async {
    final fazendas = FazendaRepository(db);
    final talhoes = TalhaoRepository(db);
    final eventos = EventoRepository(db);
    final fazendaId = await fazendas.salvar(fazenda());
    final talhaoId = await talhoes.salvar(TalhaoLocal(
        fazendaId: fazendaId, nome: '01', createdAt: agora, updatedAt: agora));
    final eventoId = await eventos.salvar(EventoLocal(
        talhaoId: talhaoId,
        tipo: 'PLANTIO',
        dataEvento: agora,
        createdAt: agora,
        updatedAt: agora));
    final naFila = (await db.getPendingItems()).length;

    await expectLater(
        fazendas.deletar(fazendaId), throwsA(isA<ExclusaoRecusada>()));
    await expectLater(
        talhoes.deletar(talhaoId), throwsA(isA<ExclusaoRecusada>()));
    expect(await fazendas.watchPorId(fazendaId).first, isNotNull);
    expect(await db.getPendingItems(), hasLength(naFila));

    await eventos.deletar(eventoId);
    await talhoes.deletar(talhaoId);
    await fazendas.deletar(fazendaId);
    expect(await fazendas.watchPorId(fazendaId).first, isNull);
  });
}

Map<String, dynamic> _item(String tipo, int id, Map<String, dynamic> data,
        {String operacao = 'UPDATE'}) =>
    {
      'entityType': tipo,
      'remoteId': id,
      'operation': operacao,
      'data': {'id': id, ...data},
    };
