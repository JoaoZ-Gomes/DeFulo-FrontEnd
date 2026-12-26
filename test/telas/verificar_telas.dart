import 'dart:io';

import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/features/auth/screens/criar_conta_screen.dart';
import 'package:defulo/features/auth/screens/login_screen.dart';
import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/screens/eventos_screen.dart';
import 'package:defulo/features/evento/screens/novo_evento_screen.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/fazenda/screens/fazenda_detail_screen.dart';
import 'package:defulo/features/fazenda/screens/fazendas_screen.dart';
import 'package:defulo/features/fazenda/screens/nova_fazenda_screen.dart';
import 'package:defulo/features/inicio/screens/main_tab_screen.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:defulo/features/inspecao/repository/inspecao_repository.dart';
import 'package:defulo/features/inspecao/screens/inspecao_form_screen.dart';
import 'package:defulo/features/inspecao/screens/laudo_screen.dart';
import 'package:defulo/features/inspecao/screens/laudos_list_screen.dart';
import 'package:defulo/features/offline/screens/offline_screen.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/model/safra_repository.dart';
import 'package:defulo/features/safra/screens/encerrar_safra_screen.dart';
import 'package:defulo/features/safra/screens/nova_safra_screen.dart';
import 'package:defulo/features/safra/screens/safra_screen.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/screens/novo_talhao_screen.dart';
import 'package:defulo/features/talhao/screens/talhao_detail_screen.dart';
import 'package:defulo/features/talhao/screens/talhoes_screen.dart';
import 'package:defulo/features/usuario/screens/editar_dados_screen.dart';
import 'package:defulo/features/usuario/screens/meus_dados_screen.dart';
import 'package:defulo/features/usuario/screens/perfil_screen.dart';
import 'package:defulo/features/usuario/screens/trocar_senha_screen.dart';
import 'package:defulo/features/usuario/screens/usuarios_screen.dart';
import 'package:defulo/shared/widgets/connectivity_wrapper.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../apoio.dart';

/// Cada tela, com e sem dados, nos dois temas: não pode estourar o espaço em
/// nenhuma largura nem com letra grande, e precisa cumprir as regras de
/// acessibilidade (contraste, tamanho de toque e botões com nome).
final _hoje = DateTime(2026, 12, 20, 9);

final _fazenda = FazendaLocal(
  id: 1,
  nome: 'Fazenda Boa Esperança do Sul',
  localizacao: 'Estrada Municipal, km 12, Irecê, BA',
  areaTotal: 1150.5,
  produtorId: 1,
  createdAt: _hoje,
  updatedAt: _hoje,
);

final _talhao = TalhaoLocal(
  id: 1,
  fazendaId: 1,
  nome: 'Norte 01',
  area: 50.5,
  culturaAtual: 'Milho',
  umidadeSolo: 18,
  createdAt: _hoje,
  updatedAt: _hoje,
);

final _safra = SafraLocal(
  talhaoId: 1,
  cultura: 'Milho',
  cultivar: 'Híbrido de Teste Superprecoce 8088',
  dataPlantio: DateTime(2026, 10, 20),
  areaHa: 50.5,
);

final _contas = [
  for (final (id, perfil, status) in [
    (1, 'ENGENHEIRO', 'PENDENTE'),
    (2, 'RTV', 'APROVADO'),
    (77, 'PRODUTOR', 'APROVADO'),
  ])
    {
      'id': id,
      'nome': 'Maria Aparecida dos Santos Oliveira',
      'email': 'maria.aparecida.oliveira@cooperativa.com.br',
      'telefone': '(74) 99999-0000',
      'perfil': perfil,
      'statusCadastro': status,
      'talhaoId': perfil == 'RTV' ? 99 : null,
    },
];

final _telas = <String, Widget Function()>{
  'login': LoginScreen.new,
  'criar conta': CriarContaScreen.new,
  'principal': MainTabScreen.new,
  'principal offline': () => const ConnectivityWrapper(child: MainTabScreen()),
  'fazendas': FazendasScreen.new,
  'nova fazenda': NovaFazendaScreen.new,
  'nova fazenda do adm': NovaFazendaScreen.new,
  'editar fazenda': () => NovaFazendaScreen(fazendaExistente: _fazenda),
  'fazenda': () => const FazendaDetailScreen(fazendaId: 1),
  'talhões': TalhoesScreen.new,
  'novo talhão': () => NovoTalhaoScreen(fazenda: _fazenda),
  'talhão': () => const TalhaoDetailScreen(talhaoId: 1),
  'abrir safra': () => NovaSafraScreen(talhao: _talhao),
  'safra aberta': () => const SafraScreen(safraId: 2),
  'safra encerrada': () => const SafraScreen(safraId: 1),
  'encerrar safra': () => EncerrarSafraScreen(safra: _safra),
  'corrigir colheita': () => EncerrarSafraScreen(
      safra: _safra.comEncerramento(em: _hoje, producaoKg: 181800)),
  'eventos': EventosScreen.new,
  'novo evento': () => NovoEventoScreen(talhao: _talhao),
  'editar pulverização': () => NovoEventoScreen.editar(
          evento: EventoLocal(
        id: 1,
        talhaoId: 1,
        tipo: 'PULVERIZACAO',
        dataEvento: _hoje,
        dados: {'aplicacao': _aplicacao.toJson()},
        createdAt: _hoje,
        updatedAt: _hoje,
      )),
  'laudos': LaudosListScreen.new,
  'novo laudo': () => const InspecaoFormScreen(talhaoId: 1),
  'laudo (engenheiro)': () => const LaudoScreen(laudoId: 1),
  'status do campo': OfflineScreen.new,
  'perfil': PerfilScreen.new,
  'perfil do adm': PerfilScreen.new,
  'usuários (adm)': UsuariosScreen.new,
  'meus dados': () => const MeusDadosScreen(usuarioId: 77),
  'trocar senha': TrocarSenhaScreen.new,
  'editar dados': () => const EditarDadosScreen(usuarioId: 77),
};

const _aplicacao = Aplicacao(
  alvo: 'Ferrugem asiática',
  areaHa: 12.5,
  volumeCalda: 150,
  produtos: [
    ProdutoAplicado(
        nome: 'Fungicida de Teste Concentrado',
        dose: 0.5,
        unidade: 'L/ha',
        carenciaDias: 30),
    ProdutoAplicado(
        nome: 'Óleo mineral', dose: 1, unidade: 'L/ha', carenciaDias: 0),
  ],
);

Future<void> _cadastrarProdutor(final DeFuloDatabase db) =>
    db.into(db.usuariosLocal).insert(UsuariosLocalCompanion.insert(
          email: 'ana@teste.com',
          nome: 'Ana Souza',
          perfil: 'PRODUTOR',
          createdAt: _hoje.toIso8601String(),
          updatedAt: _hoje.toIso8601String(),
        ));

Future<void> _semear(final DeFuloDatabase db) async {
  await FazendaRepository(db).salvar(FazendaLocal(
    nome: _fazenda.nome,
    localizacao: _fazenda.localizacao,
    areaTotal: _fazenda.areaTotal,
    produtorId: 1,
    createdAt: _hoje,
    updatedAt: _hoje,
  ));
  await TalhaoRepository(db).salvar(TalhaoLocal(
    fazendaId: 1,
    nome: _talhao.nome,
    area: _talhao.area,
    culturaAtual: _talhao.culturaAtual,
    umidadeSolo: _talhao.umidadeSolo,
    createdAt: _hoje,
    updatedAt: _hoje,
  ));
  // Um evento de antes da primeira safra, uma safra encerrada e uma aberta.
  await EventoRepository(db).salvar(EventoLocal(
    talhaoId: 1,
    tipo: 'CAPINA',
    dataEvento: _hoje,
    createdAt: _hoje,
    updatedAt: _hoje,
  ));
  await SafraRepository(db)
      .salvar(_safra.comEncerramento(em: _hoje, producaoKg: 181800));
  await SafraRepository(db).salvar(_safra);
  for (final (tipo, status) in [
    ('PULVERIZACAO', 'EXECUTADO'),
    ('PLANTIO', 'PENDENTE'),
  ]) {
    await EventoRepository(db).salvar(EventoLocal(
      talhaoId: 1,
      tipo: tipo,
      dataEvento: _hoje,
      descricao: 'Aplicação preventiva na borda norte do talhão',
      responsavel: 'Ana',
      status: status,
      custo: 12500.75,
      dados: tipo == 'PULVERIZACAO' ? {'aplicacao': _aplicacao.toJson()} : null,
      createdAt: _hoje,
      updatedAt: _hoje,
    ));
  }
  await InspecaoRepository(db).salvarInspecao(InspecaoLocal(
    fazendaId: 1,
    talhaoId: 1,
    estagioFenologico: EstagioFenologico.vegetativo,
    nivelInfestacao: NivelInfestacao.alto,
    pragas: const ['Lagarta-do-Cartucho (Spodoptera frugiperda)'],
    observacoesTecnicas: 'Focos na borda.',
    recomendacaoManejo: 'Monitorar de novo em 5 dias.',
    latitude: '-11.304512',
    longitude: '-41.855673',
    createdAt: _hoje,
    updatedAt: _hoje,
  ));
  // Como se já tivesse ido ao servidor e voltado.
  await db.update(db.inspecoesCampoLocal).write(
        const InspecoesCampoLocalCompanion(
          idRemote: Value(31),
          amostragens:
              Value('[{"praga":"Ferrugem Asiática (Phakopsora pachyrhizi)",'
                  '"unidade":"pústulas por folha","contagens":[0,3,4.5],'
                  '"nivelDeControle":2}]'),
          responsavelNome: Value('Maria Aparecida dos Santos Oliveira'),
          responsavelCrea: Value('BA-12345/D'),
        ),
      );
  final itens = await db.getPendingItems();
  await db.updateSyncQueueStatus(itens.last.id, 'ERROR',
      errorMessage: 'Nome repetido');
}

/// A fonte padrão dos testes desenha blocos largos; sem a fonte real, as
/// medidas e o contraste não valem.
Future<void> _carregarFontes() async {
  final pasta =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
  Future<ByteData> ler(final String arquivo) async =>
      ByteData.sublistView(await File('$pasta/$arquivo').readAsBytes());
  for (final familia in ['Roboto', 'FlutterTest']) {
    final fonte = FontLoader(familia);
    for (final peso in ['Regular', 'Medium', 'Bold']) {
      fonte.addFont(ler('Roboto-$peso.ttf'));
    }
    await fonte.load();
  }
}

/// Roda as verificações no [tema]. Fica em dois arquivos de teste, claro e
/// escuro, para rodarem em paralelo.
void verificarTelas(final ThemeMode tema) {
  setUpAll(() async {
    prepararSqlite();
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await initializeDateFormatting('pt_BR');
    await _carregarFontes();
  });

  for (final MapEntry(key: nome, value: criar) in _telas.entries) {
    for (final comDados in [true, false]) {
      testWidgets('$nome, ${comDados ? 'com' : 'sem'} dados', (tester) async {
        final db = DeFuloDatabase.paraTeste(NativeDatabase.memory());
        await tester.runAsync(() async {
          await _cadastrarProdutor(db);
          if (comDados) await _semear(db);
        });
        final base = sessao();
        final container = ProviderContainer(overrides: [
          cofreDeSessaoProvider.overrideWithValue(CofreFalso(Sessao(
            token: base.token,
            refreshToken: 'x',
            usuario: Usuario(
              id: 77,
              nome: 'Ana Souza',
              email: 'ana@teste.com',
              perfil: nome.contains('laudo')
                  ? 'ENGENHEIRO'
                  : nome.contains('adm')
                      ? 'ADM'
                      : 'PRODUTOR',
            ),
          ))),
          authDioProvider.overrideWithValue(
              Dio()..httpClientAdapter = ServidorFalso((_) => null)),
          connectivityServiceProvider.overrideWithValue(
              ConexaoFalsa(isOnline: !nome.contains('offline'))),
          deFuloDatabaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        ]);

        container.read(dioProvider).httpClientAdapter =
            ServidorFalso((o) => !comDados
                ? null
                : o.path.contains('?')
                    ? (200, {'content': _contas, 'last': true})
                    : (200, _contas.first));

        // Um estouro de espaço derruba o teste sozinho.
        Future<void> montar(final Size tamanho, {double letra = 1}) async {
          tester.view.physicalSize = tamanho;
          tester.view.devicePixelRatio = 1;
          await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: tema,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(letra)),
                child: child!,
              ),
              home:
                  KeyedSubtree(key: ValueKey('$tamanho$letra'), child: criar()),
            ),
          ));
          for (var i = 0; i < 6; i++) {
            await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 5)));
            await tester.pump(const Duration(milliseconds: 150));
          }
        }

        addTearDown(tester.view.reset);
        await montar(const Size(360, 800), letra: 1.5);
        await montar(const Size(1440, 900));
        await montar(const Size(360, 1300));

        final semantica = tester.ensureSemantics();
        await tester.pump();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantica.dispose();

        await tester.pumpWidget(const SizedBox());
        container.dispose();
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
