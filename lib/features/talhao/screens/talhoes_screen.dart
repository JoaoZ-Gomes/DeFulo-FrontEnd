import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../evento/screens/novo_evento_screen.dart';
import '../../fazenda/model/fazenda_repository.dart';
import '../../fazenda/providers/fazenda_providers.dart';
import '../model/talhao_repository.dart';
import '../providers/talhao_providers.dart';
import 'novo_talhao_screen.dart';
import 'talhao_detail_screen.dart';

/// Tela de Talhões.
///
/// Se [fazendaId] for informado, mostra apenas os talhões daquela fazenda.
/// Caso contrário, mostra todos os talhões cadastrados (aba principal).
class TalhoesScreen extends ConsumerStatefulWidget {
  final int? fazendaId;

  const TalhoesScreen({Key? key, this.fazendaId}) : super(key: key);

  @override
  ConsumerState<TalhoesScreen> createState() => _TalhoesScreenState();
}

class _TalhoesScreenState extends ConsumerState<TalhoesScreen> {
  @override
  Widget build(BuildContext context) {
    final talhoesAsync = widget.fazendaId != null
        ? ref.watch(talhoesPorFazendaProvider(widget.fazendaId!))
        : ref.watch(todosTalhoesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Talhões'),
      ),
      body: talhoesAsync.when(
        loading: () => const LoadingState(message: 'Carregando talhões...'),
        error: (e, _) =>
            ErrorState(message: 'Não foi possível carregar os talhões.\n$e'),
        data: (talhoes) {
          if (talhoes.isEmpty) {
            return EmptyState(
              icon: Icons.grid_on_outlined,
              title: 'Nenhum talhão cadastrado',
              message: 'Cadastre um talhão para começar a monitorar a lavoura.',
              actionLabel: 'Novo Talhão',
              onAction: () => _abrirNovoTalhao(context),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              if (widget.fazendaId != null) {
                ref.invalidate(talhoesPorFazendaProvider(widget.fazendaId!));
              } else {
                ref.invalidate(todosTalhoesProvider);
              }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: talhoes.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildTalhaoCard(context, talhoes[index]),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirNovoTalhao(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _abrirNovoTalhao(BuildContext context) async {
    if (widget.fazendaId != null) {
      final fazenda =
          await ref.read(fazendaPorIdProvider(widget.fazendaId!).future);
      if (fazenda != null && context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => NovoTalhaoScreen(fazenda: fazenda)),
        );
      }
      return;
    }

    final fazendas = await ref.read(todasFazendasProvider.future);
    if (fazendas.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Cadastre uma fazenda antes de criar um talhão.')),
        );
      }
      return;
    }

    if (!context.mounted) return;
    final selecionada = await showModalBottomSheet<FazendaLocal>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Selecione a fazenda',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            ...fazendas.map(
              (f) => ListTile(
                leading: const Icon(Icons.location_city,
                    color: AppTheme.primaryGreen),
                title: Text(f.nome),
                subtitle: Text(f.localizacao ?? ''),
                onTap: () => Navigator.of(context).pop(f),
              ),
            ),
          ],
        ),
      ),
    );

    if (selecionada != null && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => NovoTalhaoScreen(fazenda: selecionada)),
      );
    }
  }

  Widget _buildTalhaoCard(BuildContext context, TalhaoLocal talhao) {
    final umidadeCritica =
        talhao.umidadeSolo != null && talhao.umidadeSolo! < 25;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => TalhaoDetailScreen(talhaoId: talhao.id!)),
        );
      },
      child: DeFuloCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho com status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  talhao.nome,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                StatusBadge(
                  label: _getStatusLabel(talhao.status),
                  backgroundColor:
                      _getStatusColor(talhao.status).withOpacity(0.1),
                  textColor: _getStatusColor(talhao.status),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Dados principais
            Row(
              children: [
                Expanded(
                  child: InfoTile(
                    label: 'Área',
                    value: '${talhao.area?.toStringAsFixed(1) ?? '0'} ha',
                    icon: Icons.square_foot,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InfoTile(
                    label: 'Cultura',
                    value: talhao.culturaAtual ?? '-',
                    icon: Icons.agriculture,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Dados de sensor (com alerta se necessário)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: umidadeCritica
                    ? AppTheme.alertRed.withOpacity(0.05)
                    : AppTheme.backgroundWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: umidadeCritica
                      ? AppTheme.alertRed.withOpacity(0.2)
                      : AppTheme.dividerGrey,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Umidade do Solo',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              umidadeCritica
                                  ? Icons.warning_outlined
                                  : Icons.water_drop_outlined,
                              color: umidadeCritica
                                  ? AppTheme.alertRed
                                  : AppTheme.successGreen,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${talhao.umidadeSolo?.toStringAsFixed(1) ?? '-'}%',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: umidadeCritica
                                    ? AppTheme.alertRed
                                    : AppTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Temperatura',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.thermostat_outlined,
                              color: AppTheme.primaryGreen,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${talhao.temperatura?.toStringAsFixed(1) ?? '-'}°C',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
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
            const SizedBox(height: 12),

            // Ações
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => NovoEventoScreen(talhao: talhao)),
                  );
                },
                child: const Text('Registrar Evento'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusLabel(String? status) {
    return switch (status) {
      'ATIVO' => 'Ativo',
      'INATIVO' => 'Inativo',
      'PREPARACAO' => 'Em Preparação',
      _ => 'Desconhecido',
    };
  }

  Color _getStatusColor(String? status) {
    return switch (status) {
      'ATIVO' => AppTheme.successGreen,
      'INATIVO' => AppTheme.textLight,
      'PREPARACAO' => AppTheme.accentAmber,
      _ => AppTheme.textLight,
    };
  }
}
