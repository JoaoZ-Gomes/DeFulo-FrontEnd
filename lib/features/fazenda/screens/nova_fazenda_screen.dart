import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/current_user_provider.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../shared/widgets/sem_permissao.dart';
import '../model/fazenda_repository.dart';
import '../providers/fazenda_providers.dart';

/// Tela de cadastro/edição de fazenda.
///
/// Se [fazendaExistente] for informado, o formulário abre em modo de edição
/// (pré-preenchido) e salva como UPDATE em vez de criar um novo registro.
class NovaFazendaScreen extends ConsumerStatefulWidget {
  final FazendaLocal? fazendaExistente;

  const NovaFazendaScreen({Key? key, this.fazendaExistente}) : super(key: key);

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
    text: widget.fazendaExistente?.areaTotal?.toString(),
  );

  bool get _editando => widget.fazendaExistente != null;

  @override
  void dispose() {
    _nomeController.dispose();
    _localController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final produtorId = widget.fazendaExistente?.produtorId ??
        await ref.read(currentUsuarioLocalIdProvider.future);

    if (produtorId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível identificar o produtor logado.'),
          ),
        );
      }
      return;
    }

    final agora = DateTime.now();
    final fazenda = FazendaLocal(
      id: widget.fazendaExistente?.id,
      nome: _nomeController.text.trim(),
      localizacao: _localController.text.trim().isEmpty
          ? null
          : _localController.text.trim(),
      areaTotal:
          double.tryParse(_areaController.text.trim().replaceAll(',', '.')),
      produtorId: produtorId,
      createdAt: widget.fazendaExistente?.createdAt ?? agora,
      updatedAt: agora,
    );

    final notifier = ref.read(fazendaFormProvider.notifier);
    final id = await notifier.salvar(fazenda);

    if (!mounted) return;

    final state = ref.read(fazendaFormProvider);
    if (id != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_editando
                ? 'Fazenda atualizada com sucesso!'
                : 'Fazenda cadastrada com sucesso!')),
      );
      Navigator.of(context).pop();
    } else if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage!)),
      );
    }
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

    final formState = ref.watch(fazendaFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar Fazenda' : 'Nova Fazenda'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _editando
                    ? 'Editar Dados da Fazenda'
                    : 'Cadastrar Nova Fazenda',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen),
              ),
              const SizedBox(height: 24),
              DeFuloTextInput(
                label: 'Nome da Fazenda',
                hint: 'Ex: Fazenda Boa Vista',
                controller: _nomeController,
                prefixIcon: Icons.agriculture_outlined,
              ),
              const SizedBox(height: 16),
              DeFuloTextInput(
                label: 'Localização',
                hint: 'Ex: Ribeirão Preto, SP',
                controller: _localController,
                prefixIcon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 16),
              DeFuloTextInput(
                label: 'Área Total (hectares)',
                hint: 'Ex: 150',
                controller: _areaController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.straighten_outlined,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: formState.isLoading ? null : _submitValidating,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                  ),
                  child: formState.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text(
                          _editando ? 'Salvar Alterações' : 'Salvar Fazenda'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitValidating() {
    if (_nomeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome da fazenda.')),
      );
      return;
    }
    _submit();
  }
}
