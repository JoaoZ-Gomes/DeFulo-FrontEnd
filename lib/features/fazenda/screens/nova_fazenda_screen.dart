import 'package:defulo/core/providers/current_user_provider.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/escolha_em_card.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:defulo/shared/widgets/sem_permissao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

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

  /// Dono escolhido pelo administrador.
  Usuario? _produtor;

  bool get _editando => widget.fazendaExistente != null;

  @override
  void dispose() {
    _nomeController.dispose();
    _localController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  bool get _escolheProdutor =>
      !_editando &&
      (ref.read(authStateProvider).valueOrNull?.escolheProdutor ?? false);

  Future<void> _escolherProdutor() async {
    final List<Usuario> produtores;
    try {
      produtores = await ref.read(produtoresProvider.future);
    } catch (e) {
      Logger().e('Falha ao listar os produtores', error: e);
      if (mounted) {
        mostrarAviso(context, 'Não foi possível carregar os produtores.');
      }
      return;
    }
    if (!mounted) return;
    if (produtores.isEmpty) {
      mostrarAviso(context, 'Nenhum produtor cadastrado ainda.');
      return;
    }
    final escolhido = await escolherEmLista(
      context,
      titulo: 'De quem é a fazenda?',
      itens: produtores,
      icone: Icons.person_outline,
      nome: (p) => p.nome,
      detalhe: (p) => p.email.contains('@') ? p.email : null,
    );
    if (escolhido != null && mounted) setState(() => _produtor = escolhido);
  }

  /// Id local do dono da fazenda.
  Future<int?> _donoLocal() async {
    if (!_escolheProdutor) {
      return ref.read(currentUsuarioLocalIdProvider.future);
    }
    final db = await ref.read(deFuloDatabaseProvider.future);
    return registrarUsuarioLocal(db, _produtor!);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_escolheProdutor && _produtor == null) {
      mostrarAviso(context, 'Escolha de qual produtor é a fazenda.');
      return;
    }

    final existente = widget.fazendaExistente;
    final produtorId = existente?.produtorId ?? await _donoLocal();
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
            : 'A fazenda é cadastrada pelo próprio produtor ou por um '
                'administrador.',
      );
    }

    return FormularioPadrao(
      titulo: _editando ? 'Editar Fazenda' : 'Nova Fazenda',
      formKey: _formKey,
      rotuloDeSalvar: _editando ? 'Salvar Alterações' : 'Salvar Fazenda',
      salvando: ref.watch(fazendaFormProvider).isLoading,
      aoSalvar: _salvar,
      campos: [
        if (_escolheProdutor)
          EscolhaEmCard(
            icone: Icons.person_outline,
            rotulo: 'Produtor',
            nome: _produtor?.nome,
            aoEscolher: _escolherProdutor,
          ),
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
