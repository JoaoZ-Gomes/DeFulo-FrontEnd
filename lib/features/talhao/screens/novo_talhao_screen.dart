import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../shared/widgets/sem_permissao.dart';
import '../../fazenda/model/fazenda_repository.dart';
import '../model/talhao_repository.dart';
import '../providers/talhao_providers.dart';

/// Cadastro/edição de talhão, sempre vinculado a uma [fazenda].
///
/// Se [talhaoExistente] for informado, o formulário abre em modo de edição.
class NovoTalhaoScreen extends ConsumerStatefulWidget {
  final FazendaLocal fazenda;
  final TalhaoLocal? talhaoExistente;

  const NovoTalhaoScreen(
      {Key? key, required this.fazenda, this.talhaoExistente})
      : super(key: key);

  @override
  ConsumerState<NovoTalhaoScreen> createState() => _NovoTalhaoScreenState();
}

class _NovoTalhaoScreenState extends ConsumerState<NovoTalhaoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nomeController =
      TextEditingController(text: widget.talhaoExistente?.nome);
  late final _areaController =
      TextEditingController(text: widget.talhaoExistente?.area?.toString());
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

  Future<void> _submit() async {
    if (_nomeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe a identificação do talhão.')),
      );
      return;
    }

    if (_nomeController.text.trim().length > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('A identificação do talhão pode ter até 10 caracteres.')),
      );
      return;
    }

    final agora = DateTime.now();
    final talhao = TalhaoLocal(
      id: widget.talhaoExistente?.id,
      fazendaId: widget.fazenda.id!,
      nome: _nomeController.text.trim(),
      area: double.tryParse(_areaController.text.trim().replaceAll(',', '.')),
      culturaAtual: _culturaController.text.trim().isEmpty
          ? null
          : _culturaController.text.trim(),
      status: widget.talhaoExistente?.status ?? 'ATIVO',
      umidadeSolo: widget.talhaoExistente?.umidadeSolo,
      temperatura: widget.talhaoExistente?.temperatura,
      createdAt: widget.talhaoExistente?.createdAt ?? agora,
      updatedAt: agora,
    );

    final notifier = ref.read(talhaoFormProvider.notifier);
    final id = await notifier.salvar(talhao);

    if (!mounted) return;

    if (id != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_editando
                ? 'Talhão atualizado com sucesso!'
                : 'Talhão salvo com sucesso!')),
      );
      Navigator.of(context).pop();
    } else {
      final state = ref.read(talhaoFormProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'Erro ao salvar talhão.')),
      );
    }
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

    final formState = ref.watch(talhaoFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar Talhão' : 'Novo Talhão'),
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
                _editando ? 'Editar Talhão' : 'Cadastrar Talhão',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen),
              ),
              const SizedBox(height: 4),
              Text(
                'Fazenda: ${widget.fazenda.nome}',
                style: const TextStyle(fontSize: 13, color: AppTheme.textLight),
              ),
              const SizedBox(height: 24),
              DeFuloTextInput(
                label: 'Identificação do Talhão',
                hint: 'Ex: Talhão 01',
                controller: _nomeController,
                prefixIcon: Icons.grid_on_outlined,
              ),
              const SizedBox(height: 16),
              DeFuloTextInput(
                label: 'Área (hectares)',
                hint: 'Ex: 50.5',
                controller: _areaController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.straighten,
              ),
              const SizedBox(height: 16),
              DeFuloTextInput(
                label: 'Cultura Atual',
                hint: 'Ex: Soja',
                controller: _culturaController,
                prefixIcon: Icons.grass,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: formState.isLoading ? null : _submit,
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
                      : Text(_editando ? 'Salvar Alterações' : 'Salvar Talhão'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
