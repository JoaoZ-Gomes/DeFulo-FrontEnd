import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/repository/exclusao_recusada.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../model/fazenda_repository.dart';
import '../providers/fazenda_providers.dart';
import '../../talhao/screens/talhoes_screen.dart';
import 'fazenda_detail_screen.dart';
import 'nova_fazenda_screen.dart';

/// Tela de Fazendas
class FazendasScreen extends ConsumerStatefulWidget {
  const FazendasScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<FazendasScreen> createState() => _FazendasScreenState();
}

class _FazendasScreenState extends ConsumerState<FazendasScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _searching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fazendasAsync = ref.watch(todasFazendasProvider);

    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'Buscar fazenda...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (value) => setState(() => _query = value),
              )
            : const Text('Fazendas'),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_searching) {
                  _searchController.clear();
                  _query = '';
                }
                _searching = !_searching;
              });
            },
          ),
        ],
      ),
      body: fazendasAsync.when(
        loading: () => const LoadingState(message: 'Carregando fazendas...'),
        error: (error, _) => ErrorState(
          message: 'Não foi possível carregar as fazendas.\n$error',
          onRetry: () => ref.invalidate(todasFazendasProvider),
        ),
        data: (fazendas) {
          final filtradas = _query.trim().isEmpty
              ? fazendas
              : fazendas.where((f) {
                  final q = _query.toLowerCase();
                  return f.nome.toLowerCase().contains(q) ||
                      (f.localizacao ?? '').toLowerCase().contains(q);
                }).toList();

          if (fazendas.isEmpty) {
            return EmptyState(
              icon: Icons.location_city_outlined,
              title: 'Nenhuma fazenda cadastrada',
              message:
                  'Cadastre sua primeira fazenda para começar a monitorar talhões e eventos.',
              actionLabel: 'Nova Fazenda',
              onAction: () => _abrirNovaFazenda(context),
            );
          }

          if (filtradas.isEmpty) {
            return const EmptyState(
              icon: Icons.search_off,
              title: 'Nenhum resultado',
              message: 'Nenhuma fazenda encontrada para essa busca.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(todasFazendasProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtradas.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildFazendaCard(context, filtradas[index]),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirNovaFazenda(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _abrirNovaFazenda(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NovaFazendaScreen()),
    );
  }

  void _abrirEdicao(BuildContext context, FazendaLocal fazenda) {
    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => NovaFazendaScreen(fazendaExistente: fazenda)),
    );
  }

  Future<void> _confirmarExclusao(
      BuildContext context, FazendaLocal fazenda) async {
    if (!(ref.read(authStateProvider).valueOrNull?.podeAlterarFazendas ??
        false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seu perfil não pode excluir fazendas.')),
      );
      return;
    }
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir fazenda?'),
        content: Text(
          'Esta ação vai remover "${fazenda.nome}". Não é possível desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.alertRed),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou == true && fazenda.id != null) {
      final repo = await ref.read(fazendaRepositoryProvider.future);
      try {
        await repo.deletar(fazenda.id!);
      } on ExclusaoRecusada catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.mensagem)));
        }
        return;
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fazenda "${fazenda.nome}" excluída.')),
        );
      }
    }
  }

  Widget _buildFazendaCard(BuildContext context, FazendaLocal fazenda) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => FazendaDetailScreen(fazendaId: fazenda.id!),
          ),
        );
      },
      onLongPress: () => _confirmarExclusao(context, fazenda),
      child: DeFuloCard(
        padding: const EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header com imagem
            Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryGreen.withOpacity(0.8),
                    AppTheme.primaryGreen.withOpacity(0.4),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${fazenda.areaTotal?.toStringAsFixed(0) ?? '0'} ha',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 12,
                    left: 12,
                    child: Icon(
                      Icons.location_city,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ],
              ),
            ),
            // Conteúdo
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fazenda.nome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppTheme.textLight,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          fazenda.localizacao ?? 'Local não informado',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 16,
                        color: AppTheme.textLight,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          fazenda.produtorNome ?? 'Produtor não informado',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _abrirEdicao(context, fazenda),
                          child: const Text('Editar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    TalhoesScreen(fazendaId: fazenda.id),
                              ),
                            );
                          },
                          child: const Text('Talhões'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
