import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../talhao/model/talhao_repository.dart';
import '../../talhao/providers/talhao_providers.dart';
import '../../talhao/screens/novo_talhao_screen.dart';
import '../../talhao/screens/talhao_detail_screen.dart';
import '../model/fazenda_repository.dart';
import '../providers/fazenda_providers.dart';
import 'nova_fazenda_screen.dart';

class FazendaDetailScreen extends ConsumerWidget {
  final int fazendaId;

  const FazendaDetailScreen({Key? key, required this.fazendaId})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fazendaAsync = ref.watch(fazendaPorIdProvider(fazendaId));

    return Scaffold(
      appBar: AppBar(
        title: Text(fazendaAsync.valueOrNull?.nome ?? 'Fazenda'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (fazendaAsync.valueOrNull != null)
            IconButton(
              icon:
                  const Icon(Icons.edit_outlined, color: AppTheme.primaryGreen),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        NovaFazendaScreen(fazendaExistente: fazendaAsync.value),
                  ),
                );
              },
            ),
        ],
      ),
      body: fazendaAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(
          message: 'Não foi possível carregar a fazenda.\n$e',
          onRetry: () => ref.invalidate(fazendaPorIdProvider(fazendaId)),
        ),
        data: (fazenda) {
          if (fazenda == null) {
            return const ErrorState(message: 'Fazenda não encontrada.');
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DeFuloCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Produtor',
                                  style: TextStyle(
                                      color: AppTheme.textLight, fontSize: 12)),
                              Text(fazenda.produtorNome ?? 'Não informado',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('Área Total',
                                  style: TextStyle(
                                      color: AppTheme.textLight, fontSize: 12)),
                              Text(
                                  '${fazenda.areaTotal?.toStringAsFixed(0) ?? 0} ha',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (fazenda.localizacao != null)
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                size: 16, color: AppTheme.primaryGreen),
                            const SizedBox(width: 4),
                            Text(fazenda.localizacao!),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Talhões da Fazenda',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NovoTalhaoScreen(fazenda: fazenda),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Novo'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTalhoesList(context, ref, fazenda),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTalhoesList(
      BuildContext context, WidgetRef ref, FazendaLocal fazenda) {
    final talhoesAsync = ref.watch(talhoesPorFazendaProvider(fazendaId));

    return talhoesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: LoadingState(),
      ),
      error: (e, _) => ErrorState(message: 'Erro ao carregar talhões.\n$e'),
      data: (talhoes) {
        if (talhoes.isEmpty) {
          return EmptyState(
            icon: Icons.grid_on_outlined,
            title: 'Nenhum talhão cadastrado',
            message: 'Cadastre os talhões para iniciar o monitoramento',
            actionLabel: 'Novo Talhão',
            onAction: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => NovoTalhaoScreen(fazenda: fazenda)),
              );
            },
          );
        }

        return Column(
          children: talhoes
              .map(
                (talhao) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildTalhaoTile(context, talhao),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildTalhaoTile(BuildContext context, TalhaoLocal talhao) {
    return DeFuloCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => TalhaoDetailScreen(talhaoId: talhao.id!)),
        );
      },
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.accentAmber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.grid_on, color: AppTheme.accentAmber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(talhao.nome,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  '${talhao.area?.toStringAsFixed(1) ?? '0'} ha • ${talhao.culturaAtual ?? 'sem cultura'}',
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textLight),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.textLight),
        ],
      ),
    );
  }
}
