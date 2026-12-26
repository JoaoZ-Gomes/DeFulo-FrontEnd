import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/compartilhar.dart';
import 'package:defulo/core/services/localizacao.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/inspecao/model/fotos_do_laudo.dart';
import 'package:defulo/features/inspecao/screens/inspecao_form_screen.dart';
import 'package:defulo/features/inspecao/screens/laudo_screen.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../apoio.dart';

class _Gps extends Localizacao {
  final Ponto? ponto;
  const _Gps(this.ponto);

  @override
  Future<Ponto> atual() async =>
      ponto ?? (throw const SemLocalizacao('Ligue a localização do aparelho.'));
}

class _Fotos extends FotosDoLaudo {
  final File foto;
  const _Fotos(this.foto);

  @override
  Future<File?> obter(ImageSource origem, {required int usuarioId}) async =>
      foto;
}

class _Compartilhar extends Compartilhar {
  final enviados = <String, Uint8List>{};

  @override
  Future<void> pdf(String nome, Uint8List conteudo) async =>
      enviados[nome] = conteudo;
}

void main() {
  prepararSqlite();
  setUpAll(() => initializeDateFormatting('pt_BR'));
  final hoje = DateTime(2026, 12, 20, 9);
  late DeFuloDatabase db;
  late _Compartilhar compartilhar;
  late File foto;
  late ProviderContainer container;

  setUp(() {
    final pasta = Directory.systemTemp.createTempSync('defulo_laudo');
    addTearDown(() => pasta.deleteSync(recursive: true));
    foto = File('${pasta.path}/foto.png')
      ..writeAsBytesSync(File('assets/images/logo.png').readAsBytesSync());
  });

  Future<void> abrir(WidgetTester tester, Widget tela,
      {Ponto? ponto, InspecoesCampoLocalCompanion? laudo}) async {
    tester.view.physicalSize = const Size(1200, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
    compartilhar = _Compartilhar();
    await FazendaRepository(db).salvar(FazendaLocal(
        nome: 'Boa Vista',
        localizacao: 'Irecê, BA',
        produtorId: 1,
        createdAt: hoje,
        updatedAt: hoje));
    await TalhaoRepository(db).salvar(TalhaoLocal(
        fazendaId: 1,
        nome: '01',
        area: 12.5,
        culturaAtual: 'Soja',
        createdAt: hoje,
        updatedAt: hoje));
    if (laudo != null) await db.into(db.inspecoesCampoLocal).insert(laudo);
    container = ProviderContainer(overrides: [
      cofreDeSessaoProvider.overrideWithValue(CofreFalso(Sessao(
        token: jwt(validade: const Duration(hours: 2)),
        refreshToken: 'x',
        usuario: const Usuario(
            id: 3, nome: 'Bia', email: 'b@b.c', perfil: 'ENGENHEIRO'),
      ))),
      authDioProvider.overrideWithValue(
          Dio()..httpClientAdapter = ServidorFalso((_) => null)),
      connectivityServiceProvider.overrideWithValue(ConexaoFalsa()),
      localizacaoProvider.overrideWithValue(_Gps(ponto)),
      fotosDoLaudoProvider.overrideWithValue(_Fotos(foto)),
      compartilharProvider.overrideWithValue(compartilhar),
      deFuloDatabaseProvider.overrideWith((ref) {
        ref.onDispose(db.close);
        return db;
      }),
    ]);
    container.read(dioProvider).httpClientAdapter = ServidorFalso((_) => null);
    container.read(authStateProvider);
    await tester.pump();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: AppTheme.light(), home: tela),
    ));
    // Arquivos de verdade não andam no relógio simulado do teste.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> fechar(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
  }

  InspecoesCampoLocalCompanion laudo({
    int? idRemoto = 31,
    String? crea = 'BA-12345/D',
    String? fotoLocal,
    String? fotoUrl,
  }) =>
      InspecoesCampoLocalCompanion.insert(
        fazendaId: 1,
        talhaoId: 1,
        estagioFenologico: 'ENCHIMENTOGRAOS',
        nivelInfestacao: 'ALTO',
        pragas: const Value('["Ferrugem Asiática (Phakopsora pachyrhizi)"]'),
        observacoesTecnicas: const Value(
            'Pústulas no terço médio – 8 em 10 plantas “severas” 🌱'),
        recomendacaoManejo: Value('Reavaliar após a aplicação. ' * 60),
        latitude: const Value('-11.304512'),
        longitude: const Value('-41.855673'),
        idRemote: Value(idRemoto),
        responsavelNome: Value(idRemoto == null ? null : 'Beatriz Conceição'),
        responsavelCrea: Value(crea),
        fotoPathLocal: Value(fotoLocal),
        fotoUrl: Value(fotoUrl),
        createdAt: '2026-12-20T12:00:00Z',
        updatedAt: '2026-12-20T12:00:00Z',
      );

  testWidgets('laudo guarda o GPS e a foto', (tester) async {
    await abrir(tester, const InspecaoFormScreen(talhaoId: 1),
        ponto: const Ponto(-11.3045123, -41.8556734, 7.6));
    expect(find.text('Capturada, com margem de 8 m'), findsOneWidget);

    await tester.tap(find.text('Tirar foto'));
    await tester.pumpAndSettle();
    expect(find.text('Remover'), findsOneWidget);
    await tester.tap(find.text('Salvar Laudo'));
    await tester.pumpAndSettle();

    final salvo = (await db.select(db.inspecoesCampoLocal).get()).single;
    expect(salvo.latitude, '-11.304512');
    expect(salvo.longitude, '-41.855673');
    expect(salvo.fotoPathLocal, foto.path);
    final fila = (await db.select(db.syncQueue).get()).last;
    expect((jsonDecode(fila.payload) as Map)['fotoPathLocal'], foto.path);
    await fechar(tester);
  });

  testWidgets('sem GPS mostra o motivo e ainda deixa salvar', (tester) async {
    await abrir(tester, const InspecaoFormScreen(talhaoId: 1));
    expect(find.text('Ligue a localização do aparelho.'), findsOneWidget);
    await tester.tap(find.text('Salvar Laudo'));
    await tester.pumpAndSettle();
    final salvo = (await db.select(db.inspecoesCampoLocal).get()).single;
    expect(salvo.latitude, isNull);
    await fechar(tester);
  });

  testWidgets('gera o PDF com foto e texto longo', (tester) async {
    await abrir(tester, const LaudoScreen(laudoId: 1),
        laudo: laudo(fotoLocal: foto.path));
    await tester.tap(find.text('Compartilhar PDF'));
    for (var i = 0; i < 100 && compartilhar.enviados.isEmpty; i++) {
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)));
    }
    final pdf = compartilhar.enviados['laudo-31.pdf']!;
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    final destino = Platform.environment['SALVAR_PDF'];
    if (destino != null) File(destino).writeAsBytesSync(pdf);
    await fechar(tester);
  });

  testWidgets('PDF exige envio, CREA e a foto', (tester) async {
    await abrir(tester, const LaudoScreen(laudoId: 1),
        laudo: laudo(idRemoto: null));
    expect(find.textContaining('depois que o laudo for sincronizado'),
        findsOneWidget);
    await fechar(tester);

    await abrir(tester, const LaudoScreen(laudoId: 1),
        laudo: laudo(crea: null));
    expect(find.textContaining('informar o CREA'), findsOneWidget);
    expect(find.text('Compartilhar PDF'), findsNothing);
    await fechar(tester);

    await abrir(tester, const LaudoScreen(laudoId: 1),
        laudo: laudo(fotoUrl: '/api/files/inspecoes/x.jpg'));
    await tester.tap(find.text('Compartilhar PDF'));
    await tester.pumpAndSettle();
    expect(
        find.textContaining('A foto não está neste aparelho'), findsOneWidget);
    expect(compartilhar.enviados, isEmpty);
    await fechar(tester);
  });
}
