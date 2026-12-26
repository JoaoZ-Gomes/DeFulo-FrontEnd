import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/model/tipo_evento.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/evento/widgets/campos_da_aplicacao.dart';
import 'package:defulo/features/evento/widgets/confirmar_colheita.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/campo_de_data.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:defulo/shared/widgets/grade_de_opcoes.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Registro/edição de evento de manejo, sempre vinculado a um talhão.
class NovoEventoScreen extends ConsumerStatefulWidget {
  final TalhaoLocal? talhao;
  final EventoLocal? eventoExistente;

  /// Cria um evento novo no [talhao].
  const NovoEventoScreen({super.key, required TalhaoLocal this.talhao})
      : eventoExistente = null;

  /// Edita um evento já registrado.
  const NovoEventoScreen.editar({super.key, required EventoLocal evento})
      : talhao = null,
        eventoExistente = evento;

  @override
  ConsumerState<NovoEventoScreen> createState() => _NovoEventoScreenState();
}

class _NovoEventoScreenState extends ConsumerState<NovoEventoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _descricaoController =
      TextEditingController(text: widget.eventoExistente?.descricao);
  late final _responsavelController =
      TextEditingController(text: widget.eventoExistente?.responsavel);
  late final _quantidadeController =
      TextEditingController(text: widget.eventoExistente?.quantidade);
  late final _custoController = TextEditingController(
      text: Formatos.numeroParaCampo(widget.eventoExistente?.custo));
  late String _tipo =
      widget.eventoExistente?.tipo ?? TipoEvento.irrigacao.codigo;

  late DateTime _data = widget.eventoExistente?.dataEvento ?? DateTime.now();
  late bool _executado = widget.eventoExistente?.executado ?? false;
  late final _aplicacao = AplicacaoController(
    widget.eventoExistente?.aplicacao,
    areaDoTalhao: widget.talhao?.area,
  );

  bool get _editando => widget.eventoExistente != null;
  bool get _pulverizacao => _tipo == TipoEvento.pulverizacao.codigo;

  /// Na pulverização a dose substitui a quantidade, que só aparece em registro
  /// antigo que já a tenha.
  bool get _usaQuantidade =>
      !_pulverizacao || (widget.eventoExistente?.quantidade ?? '').isNotEmpty;

  @override
  void dispose() {
    _descricaoController.dispose();
    _responsavelController.dispose();
    _quantidadeController.dispose();
    _custoController.dispose();
    _aplicacao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final agora = DateTime.now();
    if (_executado && _data.isAfter(agora)) {
      mostrarAviso(context, 'Um evento executado não pode ter data futura.');
      return;
    }
    final existente = widget.eventoExistente;
    final talhaoId = widget.talhao?.id ?? existente!.talhaoId;
    if (_tipo == TipoEvento.colheita.codigo &&
        !await confirmarColheita(context, ref,
            talhaoId: talhaoId, dia: _data)) {
      return;
    }
    final descricao = _descricaoController.text.trim();
    final responsavel = _responsavelController.text.trim();
    final quantidade = _quantidadeController.text.trim();
    final custo = Formatos.lerNumero(_custoController.text) ?? 0;
    final id = await ref.read(eventoFormProvider.notifier).salvar(
          EventoLocal(
            id: existente?.id,
            talhaoId: talhaoId,
            tipo: _tipo,
            dataEvento: _data,
            descricao: descricao.isEmpty ? 'Sem observações' : descricao,
            responsavel: responsavel.isEmpty ? null : responsavel,
            // Até o centavo, como o servidor guarda.
            custo: custo == 0 ? null : (custo * 100).round() / 100,
            dados: {
              if (_usaQuantidade && quantidade.isNotEmpty)
                'quantidade': quantidade,
              if (_pulverizacao) 'aplicacao': _aplicacao.valor.toJson(),
            },
            status: switch (existente?.status) {
              _ when _executado => 'EXECUTADO',
              'CANCELADO' => 'CANCELADO',
              _ => 'PENDENTE',
            },
            createdAt: existente?.createdAt ?? agora,
            updatedAt: agora,
          ),
        );

    if (!mounted) return;
    if (id == null) {
      mostrarAviso(context, ref.read(eventoFormProvider).errorMessage!);
      return;
    }
    mostrarAviso(context, _editando ? 'Evento atualizado.' : 'Evento salvo.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final talhao = widget.talhao ??
        ref
            .watch(talhaoPorIdProvider(widget.eventoExistente!.talhaoId))
            .valueOrNull;

    return FormularioPadrao(
      titulo: _editando ? 'Editar Evento' : 'Registrar Evento',
      contexto: talhao == null ? null : 'Talhão: ${talhao.nome}',
      formKey: _formKey,
      rotuloDeSalvar: _editando ? 'Salvar Alterações' : 'Salvar Evento',
      salvando: ref.watch(eventoFormProvider).isLoading,
      aoSalvar: _salvar,
      campos: [
        Column(
          children: [
            const TituloDeSecao('Tipo de evento'),
            GradeDeOpcoes(
              opcoes: TipoEvento.values,
              selecionada: TipoEvento.deCodigo(_tipo),
              emoji: (tipo) => tipo.emoji,
              label: (tipo) => tipo.label,
              aoEscolher: (tipo) => setState(() => _tipo = tipo.codigo),
            ),
            const SizedBox(height: AppEspacos.xs),
          ],
        ),
        CampoDeData(
          label: 'Data',
          valor: _data,
          aoMudar: (data) => setState(() => _data = data),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Já foi executado'),
          subtitle: const Text('Deixe desligado se ainda está planejado.'),
          value: _executado,
          onChanged: (valor) => setState(() => _executado = valor),
        ),
        if (_pulverizacao) CamposDaAplicacao(controller: _aplicacao),
        DeFuloTextInput(
          label: _pulverizacao
              ? 'Observações (opcional)'
              : 'Descrição / Observações',
          hint: _pulverizacao
              ? 'Ex.: Vento fraco, aplicação no fim da tarde'
              : 'Ex.: Aplicação de fertilizante mineral',
          controller: _descricaoController,
          prefixIcon: Icons.description_outlined,
          maxLength: 5000,
          validator: (valor) => _pulverizacao && (valor ?? '').trim().isEmpty
              ? null
              : Validadores.minimo(
                  3, 'Descreva o evento com pelo menos 3 letras.')(valor),
        ),
        DeFuloTextInput(
          label: 'Responsável (opcional)',
          hint: 'Ex.: João Silva',
          controller: _responsavelController,
          prefixIcon: Icons.person_outline,
          textCapitalization: TextCapitalization.words,
          maxLength: 100,
        ),
        DeFuloTextInput(
          label: 'Custo total em R\$ (opcional)',
          hint: 'Ex.: 1250,50',
          controller: _custoController,
          prefixIcon: Icons.payments_outlined,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          maxLength: 12,
          validator: Validadores.naoNegativo(obrigatorio: false),
        ),
        if (_usaQuantidade)
          DeFuloTextInput(
            label: 'Quantidade aplicada (opcional)',
            hint: 'Ex.: 20mm, 150kg/ha, 2L/ha',
            controller: _quantidadeController,
            prefixIcon: Icons.straighten,
            textCapitalization: TextCapitalization.none,
            textInputAction: TextInputAction.done,
            maxLength: 100,
          ),
      ],
    );
  }
}
