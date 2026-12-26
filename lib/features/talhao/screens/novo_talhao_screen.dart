import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:defulo/shared/widgets/sem_permissao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cadastro de talhão na [fazenda] ou, com [talhaoExistente], edição.
class NovoTalhaoScreen extends ConsumerStatefulWidget {
  final FazendaLocal fazenda;
  final TalhaoLocal? talhaoExistente;

  const NovoTalhaoScreen({
    super.key,
    required this.fazenda,
    this.talhaoExistente,
  });

  @override
  ConsumerState<NovoTalhaoScreen> createState() => _NovoTalhaoScreenState();
}

class _NovoTalhaoScreenState extends ConsumerState<NovoTalhaoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nomeController =
      TextEditingController(text: widget.talhaoExistente?.nome);
  late final _areaController = TextEditingController(
    text: Formatos.numeroParaCampo(widget.talhaoExistente?.area),
  );
  late final _culturaController =
      TextEditingController(text: widget.talhaoExistente?.culturaAtual);

  bool get _editando => widget.talhaoExistente != null;

  @override
  void dispose() {
    _nomeController.dispose();
    _areaController.dispose();
    _culturaController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final agora = DateTime.now();
    final existente = widget.talhaoExistente;
    final id = await ref.read(talhaoFormProvider.notifier).salvar(
          TalhaoLocal(
            id: existente?.id,
            fazendaId: widget.fazenda.id!,
            nome: _nomeController.text.trim(),
            area: Formatos.lerNumero(_areaController.text),
            culturaAtual: _culturaController.text.trim(),
            status: existente?.status ?? 'ATIVO',
            umidadeSolo: existente?.umidadeSolo,
            temperatura: existente?.temperatura,
            createdAt: existente?.createdAt ?? agora,
            updatedAt: agora,
          ),
        );

    if (!mounted) return;
    if (id == null) {
      mostrarAviso(context, ref.read(talhaoFormProvider).errorMessage!);
      return;
    }
    mostrarAviso(context, _editando ? 'Talhão atualizado.' : 'Talhão salvo.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(authStateProvider).valueOrNull;
    if (!(usuario?.podeAlterarFazendas ?? false)) {
      return const SemPermissao(
        titulo: 'Talhão',
        mensagem: 'Seu perfil não pode cadastrar nem alterar talhões.',
      );
    }

    return FormularioPadrao(
      titulo: _editando ? 'Editar Talhão' : 'Novo Talhão',
      contexto: 'Fazenda: ${widget.fazenda.nome}',
      formKey: _formKey,
      rotuloDeSalvar: _editando ? 'Salvar Alterações' : 'Salvar Talhão',
      salvando: ref.watch(talhaoFormProvider).isLoading,
      aoSalvar: _salvar,
      campos: [
        DeFuloTextInput(
          label: 'Identificação do talhão',
          hint: 'Ex.: Norte 01 (até 10 caracteres)',
          controller: _nomeController,
          prefixIcon: Icons.grid_on_outlined,
          maxLength: 10,
          validator:
              Validadores.obrigatorio('Informe a identificação do talhão.'),
        ),
        DeFuloTextInput(
          label: 'Área (hectares)',
          hint: 'Ex.: 50,5',
          controller: _areaController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: Icons.straighten,
          validator: Validadores.area(),
        ),
        DeFuloTextInput(
          label: 'Cultura atual',
          hint: 'Ex.: Soja',
          controller: _culturaController,
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.grass,
          maxLength: 50,
          validator: Validadores.obrigatorio('Informe a cultura do talhão.'),
        ),
      ],
    );
  }
}
