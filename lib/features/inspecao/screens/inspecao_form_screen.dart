import 'dart:io';

import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/localizacao.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/inspecao/model/fotos_do_laudo.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:defulo/features/inspecao/providers/inspecao_providers.dart';
import 'package:defulo/features/inspecao/widgets/escolha_de_nivel.dart';
import 'package:defulo/features/inspecao/widgets/escolha_de_pragas.dart';
import 'package:defulo/features/inspecao/widgets/foto_da_inspecao.dart';
import 'package:defulo/features/inspecao/widgets/local_da_inspecao.dart';
import 'package:defulo/features/inspecao/widgets/secao_do_laudo.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/escolha_em_card.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:defulo/shared/widgets/grade_de_opcoes.dart';
import 'package:defulo/shared/widgets/sem_permissao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

/// Registro de laudo de inspeção fitossanitária.
///
/// Salva no banco local e libera a tela na hora; o envio ao servidor acontece
/// em segundo plano, quando há conexão.
class InspecaoFormScreen extends ConsumerStatefulWidget {
  /// Talhão já escolhido, se veio da tela dele.
  final int? talhaoId;

  const InspecaoFormScreen({super.key, this.talhaoId});

  @override
  ConsumerState<InspecaoFormScreen> createState() => _InspecaoFormScreenState();
}

class _InspecaoFormScreenState extends ConsumerState<InspecaoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _observacoesController = TextEditingController();
  final _prescricaoController = TextEditingController();
  final Set<String> _pragas = {};
  EstagioFenologico _estagio = EstagioFenologico.vegetativo;
  NivelInfestacao _nivel = NivelInfestacao.ausente;

  File? _foto;
  Ponto? _ponto;
  String? _falhaDoGps;
  bool _lendoGps = false;

  /// Talhão escolhido aqui; sem escolha, vale o da tela anterior.
  TalhaoLocal? _talhaoEscolhido;

  @override
  void initState() {
    super.initState();
    if (ref.read(authStateProvider).valueOrNull?.podeFazerLaudo ?? false) {
      _lerGps();
    }
  }

  Future<void> _lerGps() async {
    setState(() => _lendoGps = true);
    Ponto? ponto;
    String? falha;
    try {
      ponto = await ref.read(localizacaoProvider).atual();
    } on SemLocalizacao catch (e) {
      falha = e.mensagem;
    }
    if (!mounted) return;
    setState(() {
      // Uma nova tentativa que falha não apaga o ponto já lido.
      _ponto = ponto ?? _ponto;
      _falhaDoGps = falha;
      _lendoGps = false;
    });
  }

  Future<void> _obterFoto(final ImageSource origem) async {
    final usuario = ref.read(authStateProvider).valueOrNull;
    if (usuario == null) return;
    try {
      final foto = await ref
          .read(fotosDoLaudoProvider)
          .obter(origem, usuarioId: usuario.id);
      if (foto != null && mounted) setState(() => _foto = foto);
    } catch (e) {
      Logger().w('Foto não obtida', error: e);
      if (mounted) {
        mostrarAviso(context,
            'Não foi possível obter a foto. Verifique a permissão da câmera.');
      }
    }
  }

  @override
  void dispose() {
    _observacoesController.dispose();
    _prescricaoController.dispose();
    super.dispose();
  }

  /// Talhão do laudo. [talhoes] é null enquanto o banco local carrega.
  TalhaoLocal? _talhao(final List<TalhaoLocal>? talhoes) =>
      _talhaoEscolhido ??
      talhoes?.where((t) => t.id == widget.talhaoId).firstOrNull;

  String _nomeDaFazenda(final int id) =>
      ref
          .read(todasFazendasProvider)
          .valueOrNull
          ?.where((f) => f.id == id)
          .firstOrNull
          ?.nome ??
      '';

  Future<void> _escolherTalhao(final List<TalhaoLocal> talhoes) async {
    if (talhoes.isEmpty) {
      mostrarAviso(context, 'Cadastre um talhão antes de fazer um laudo.');
      return;
    }
    final escolhido = await escolherEmLista(
      context,
      titulo: 'Selecione o talhão',
      itens: talhoes,
      icone: Icons.grid_on,
      nome: (t) => t.nome,
      detalhe: (t) => _nomeDaFazenda(t.fazendaId),
    );
    if (escolhido != null && mounted) {
      setState(() => _talhaoEscolhido = escolhido);
    }
  }

  String? _textoOuNull(final TextEditingController controller) {
    final texto = controller.text.trim();
    return texto.isEmpty ? null : texto;
  }

  Future<void> _salvar() async {
    final talhao = _talhao(ref.read(todosTalhoesProvider).valueOrNull);
    if (talhao == null) {
      mostrarAviso(context, 'Selecione o talhão inspecionado.');
      return;
    }
    if (_pragas.isEmpty && _nivel != NivelInfestacao.ausente) {
      mostrarAviso(
          context, 'Selecione ao menos uma praga para o nível informado.');
      return;
    }

    final agora = DateTime.now().toUtc();
    final id = await ref.read(inspecaoFormProvider.notifier).salvar(
          InspecaoLocal(
            fazendaId: talhao.fazendaId,
            talhaoId: talhao.id!,
            estagioFenologico: _estagio,
            nivelInfestacao: _nivel,
            pragas: _pragas.toList(),
            observacoesTecnicas: _textoOuNull(_observacoesController),
            recomendacaoManejo: _textoOuNull(_prescricaoController),
            // Seis casas dão precisão de centímetros, mais que a do GPS.
            latitude: _ponto?.latitude.toStringAsFixed(6),
            longitude: _ponto?.longitude.toStringAsFixed(6),
            fotoPathLocal: _foto?.path,
            createdAt: agora,
            updatedAt: agora,
          ),
        );

    if (!mounted) return;
    if (id == null) {
      mostrarAviso(context, ref.read(inspecaoFormProvider).errorMessage!);
      return;
    }
    mostrarAviso(context,
        'Laudo salvo no aparelho. Ele será enviado quando houver conexão.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(authStateProvider).valueOrNull;
    if (!(usuario?.podeFazerLaudo ?? false)) {
      return const SemPermissao(
        titulo: 'Inspeção Fitossanitária',
        mensagem: 'Só engenheiros agrônomos registram laudos de inspeção.',
      );
    }

    ref.watch(todasFazendasProvider); // nomes mostrados junto dos talhões
    final talhoes = ref.watch(todosTalhoesProvider).valueOrNull;
    final talhao = _talhao(talhoes);

    return FormularioPadrao(
      titulo: 'Nova Inspeção',
      contexto: 'Os dados ficam salvos no aparelho, mesmo sem internet.',
      formKey: _formKey,
      rotuloDeSalvar: 'Salvar Laudo',
      salvando: ref.watch(inspecaoFormProvider).isLoading,
      aoSalvar: _salvar,
      campos: [
        SecaoDoLaudo(
          numero: 1,
          titulo: 'Local da Inspeção',
          child: Column(
            children: [
              EscolhaEmCard(
                icone: Icons.map_outlined,
                rotulo: 'Talhão selecionado',
                nome: talhao == null
                    ? null
                    : '${talhao.nome} · ${_nomeDaFazenda(talhao.fazendaId)}',
                aoEscolher:
                    talhoes == null ? null : () => _escolherTalhao(talhoes),
              ),
              const SizedBox(height: AppEspacos.sm),
              LocalDaInspecao(
                ponto: _ponto,
                falha: _falhaDoGps,
                lendo: _lendoGps,
                aoLer: _lerGps,
              ),
            ],
          ),
        ),
        SecaoDoLaudo(
          numero: 2,
          titulo: 'Estágio Fenológico',
          child: GradeDeOpcoes(
            opcoes: EstagioFenologico.values,
            selecionada: _estagio,
            emoji: (estagio) => estagio.emoji,
            label: (estagio) => estagio.label,
            aoEscolher: (estagio) => setState(() => _estagio = estagio),
          ),
        ),
        SecaoDoLaudo(
          numero: 3,
          titulo: 'Nível de Infestação',
          explicacao: 'Pela Escala Diagramática, Alto e Crítico são níveis de '
              'ação.',
          child: EscolhaDeNivel(
            selecionado: _nivel,
            aoEscolher: (nivel) => setState(() => _nivel = nivel),
          ),
        ),
        SecaoDoLaudo(
          numero: 4,
          titulo: 'Pragas / Doenças Detectadas',
          child: EscolhaDePragas(
            selecionadas: _pragas,
            aoMudar: (praga, {required marcada}) => setState(
                () => marcada ? _pragas.add(praga) : _pragas.remove(praga)),
          ),
        ),
        SecaoDoLaudo(
          numero: 5,
          titulo: 'Foto (opcional)',
          child: FotoDaInspecao(
            foto: _foto,
            aoObter: _obterFoto,
            aoRemover: () => setState(() => _foto = null),
          ),
        ),
        SecaoDoLaudo(
          numero: 6,
          titulo: 'Observações Técnicas',
          child: DeFuloTextInput(
            label: 'Observações (opcional)',
            hint: 'Distribuição da praga, áreas críticas, condições '
                'climáticas...',
            controller: _observacoesController,
            maxLines: 4,
          ),
        ),
        SecaoDoLaudo(
          numero: 7,
          titulo: 'Prescrição de Manejo',
          explicacao: 'Não substitui o receituário agronômico.',
          child: DeFuloTextInput(
            label: 'Recomendação técnica (opcional)',
            hint: 'Produto, dose, carência e quando monitorar de novo',
            controller: _prescricaoController,
            maxLines: 4,
          ),
        ),
      ],
    );
  }
}
