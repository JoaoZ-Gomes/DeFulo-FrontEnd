import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/model/tipo_evento.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/validadores.dart';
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
  late String _tipo =
      widget.eventoExistente?.tipo ?? TipoEvento.irrigacao.codigo;

  bool get _editando => widget.eventoExistente != null;

  @override
  void dispose() {
    _descricaoController.dispose();
    _responsavelController.dispose();
    _quantidadeController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final agora = DateTime.now();
    final existente = widget.eventoExistente;
    final responsavel = _responsavelController.text.trim();
    final quantidade = _quantidadeController.text.trim();
    final id = await ref.read(eventoFormProvider.notifier).salvar(
          EventoLocal(
            id: existente?.id,
            talhaoId: widget.talhao?.id ?? existente!.talhaoId,
            tipo: _tipo,
            dataEvento: existente?.dataEvento ?? agora,
            descricao: _descricaoController.text.trim(),
            responsavel: responsavel.isEmpty ? null : responsavel,
            dados: quantidade.isEmpty ? null : {'quantidade': quantidade},
            status: existente?.status ?? 'PENDENTE',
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
        DeFuloTextInput(
          label: 'Descrição / Observações',
          hint: 'Ex.: Aplicação de fertilizante mineral',
          controller: _descricaoController,
          prefixIcon: Icons.description_outlined,
          maxLength: 5000,
          validator: Validadores.minimo(
              3, 'Descreva o evento com pelo menos 3 letras.'),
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
