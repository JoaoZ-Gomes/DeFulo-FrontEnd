import 'package:defulo/core/providers/current_user_provider.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:defulo/shared/widgets/sem_permissao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cadastro de fazenda ou, com [fazendaExistente], edição.
class NovaFazendaScreen extends ConsumerStatefulWidget {
  final FazendaLocal? fazendaExistente;

  const NovaFazendaScreen({super.key, this.fazendaExistente});

  @override
  ConsumerState<NovaFazendaScreen> createState() => _NovaFazendaScreenState();
}

class _NovaFazendaScreenState extends ConsumerState<NovaFazendaScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nomeController =
      TextEditingController(text: widget.fazendaExistente?.nome);
  late final _localController =
      TextEditingController(text: widget.fazendaExistente?.localizacao);
  late final _areaController = TextEditingController(
    text: Formatos.numeroParaCampo(widget.fazendaExistente?.areaTotal),
  );

  bool get _editando => widget.fazendaExistente != null;

  @override
  void dispose() {
    _nomeController.dispose();
    _localController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final existente = widget.fazendaExistente;
    final produtorId = existente?.produtorId ??
        await ref.read(currentUsuarioLocalIdProvider.future);
    if (!mounted) return;
    if (produtorId == null) {
      mostrarAviso(context, 'Não foi possível identificar o produtor logado.');
      return;
    }

    final agora = DateTime.now();
    final local = _localController.text.trim();
    final id = await ref.read(fazendaFormProvider.notifier).salvar(
          FazendaLocal(
            id: existente?.id,
            nome: _nomeController.text.trim(),
            localizacao: local.isEmpty ? null : local,
            areaTotal: Formatos.lerNumero(_areaController.text),
            produtorId: produtorId,
            createdAt: existente?.createdAt ?? agora,
            updatedAt: agora,
          ),
        );

    if (!mounted) return;
    if (id == null) {
      mostrarAviso(context, ref.read(fazendaFormProvider).errorMessage!);
      return;
    }
    mostrarAviso(
        context, _editando ? 'Fazenda atualizada.' : 'Fazenda cadastrada.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(authStateProvider).valueOrNull;
    final permitido = _editando
        ? usuario?.podeAlterarFazendas
        : usuario?.podeCadastrarFazenda;
    if (!(permitido ?? false)) {
      return SemPermissao(
        titulo: 'Fazenda',
        mensagem: _editando
            ? 'Seu perfil não pode alterar fazendas.'
            : 'Pelo app, a fazenda é cadastrada pelo próprio produtor.',
      );
    }

    return FormularioPadrao(
      titulo: _editando ? 'Editar Fazenda' : 'Nova Fazenda',
      formKey: _formKey,
      rotuloDeSalvar: _editando ? 'Salvar Alterações' : 'Salvar Fazenda',
      salvando: ref.watch(fazendaFormProvider).isLoading,
      aoSalvar: _salvar,
      campos: [
        DeFuloTextInput(
          label: 'Nome da fazenda',
          hint: 'Ex.: Fazenda Boa Vista',
          controller: _nomeController,
          prefixIcon: Icons.agriculture_outlined,
          maxLength: 100,
          validator: Validadores.minimo(
              2, 'Informe o nome da fazenda, com pelo menos 2 letras.'),
        ),
        DeFuloTextInput(
          label: 'Localização (opcional)',
          hint: 'Ex.: Ribeirão Preto, SP',
          controller: _localController,
          prefixIcon: Icons.location_on_outlined,
          maxLength: 200,
        ),
        DeFuloTextInput(
          label: 'Área total (hectares)',
          hint: 'Ex.: 150',
          controller: _areaController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.straighten_outlined,
          validator: Validadores.area(),
        ),
      ],
    );
  }
}
