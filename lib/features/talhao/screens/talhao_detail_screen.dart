import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/repository/exclusao_recusada.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../evento/model/evento_repository.dart';
import '../../evento/providers/evento_providers.dart';
import '../../evento/screens/novo_evento_screen.dart';
import '../model/talhao_repository.dart';
import '../providers/talhao_providers.dart';
import 'novo_talhao_screen.dart';
import '../../fazenda/providers/fazenda_providers.dart';

class TalhaoDetailScreen extends ConsumerWidget {
  final int talhaoId;

  const TalhaoDetailScreen({Key? key, required this.talhaoId})
      : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final talhaoAsync = ref.watch(talhaoPorIdProvider(talhaoId));

    return Scaffold(
      appBar: AppBar(
        title: Text(talhaoAsync.valueOrNull != null
            ? 'Detalhes: ${talhaoAsync.value!.nome}'
            : 'Talhão'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (talhaoAsync.valueOrNull != null)
            IconButton(
              icon:
                  const Icon(Icons.edit_outlined, color: AppTheme.primaryGreen),
              onPressed: () async {
                final fazenda = await ref.read(
                  fazendaPorIdProvider(talhaoAsync.value!.fazendaId).future,
                );
                if (fazenda != null && context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NovoTalhaoScreen(
                        fazenda: fazenda,
                        talhaoExistente: talhaoAsync.value,
                      ),
                    ),
                  );
                }
              },
            ),
          if (talhaoAsync.valueOrNull != null &&
              (ref.watch(authStateProvider).valueOrNull?.podeAlterarFazendas ??
                  false))
            IconButton(
              tooltip: 'Excluir talhão',
              icon: const Icon(Icons.delete_outline, color: AppTheme.alertRed),
              onPressed: () => _excluirTalhao(context, ref, talhaoAsync.value!),
            ),
        ],
      ),
      body: talhaoAsync.when(
        loading: () => const LoadingState(),
        error: (e, _) => ErrorState(message: 'Erro ao carregar talhão.\n$e'),
        data: (talhao) {
          if (talhao == null) {
            return const ErrorState(message: 'Talhão não encontrado.');
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DeFuloCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStat('Área',
                              '${talhao.area?.toStringAsFixed(1) ?? 0} ha'),
                          _buildStat(
                              'Cultura', talhao.culturaAtual ?? 'Nenhuma'),
                          _buildStat('Status', talhao.status ?? 'ATIVO'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Umidade do Solo',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('${talhao.umidadeSolo ?? 0}%',
                              style: const TextStyle(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.bold)),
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
                      'Histórico de Eventos',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => NovoEventoScreen(talhao: talhao)),
                        );
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Novo'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildEventosList(context, ref, talhao),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEventosList(
      BuildContext context, WidgetRef ref, TalhaoLocal talhao) {
    final eventosAsync = ref.watch(eventosPorTalhaoProvider(talhaoId));

    return eventosAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: LoadingState(),
      ),
      error: (e, _) => ErrorState(message: 'Erro ao carregar eventos.\n$e'),
      data: (eventos) {
        if (eventos.isEmpty) {
          return EmptyState(
            icon: Icons.history,
            title: 'Nenhum evento recente',
            message: 'Não há registros de manejo para este talhão.',
            actionLabel: 'Adicionar Evento',
            onAction: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => NovoEventoScreen(talhao: talhao)),
              );
            },
          );
        }

        return Column(
          children: eventos
              .map((evento) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildEventoTile(context, ref, evento),
                  ))
              .toList(),
        );
      },
    );
  }

  Future<bool> _confirmar(BuildContext context, String titulo) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: const Text('Não é possível desfazer.'),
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
    return confirmou ?? false;
  }

  Future<void> _excluirTalhao(
      BuildContext context, WidgetRef ref, TalhaoLocal talhao) async {
    if (!await _confirmar(context, 'Excluir o talhão "${talhao.nome}"?'))
      return;
    final repo = await ref.read(talhaoRepositoryProvider.future);
    try {
      await repo.deletar(talhao.id!);
      if (context.mounted) Navigator.of(context).pop();
    } on ExclusaoRecusada catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.mensagem)));
      }
    }
  }

  Future<void> _excluirEvento(
      BuildContext context, WidgetRef ref, EventoLocal evento) async {
    if (!await _confirmar(context, 'Excluir este evento?')) return;
    final repo = await ref.read(eventoRepositoryProvider.future);
    await repo.deletar(evento.id!);
  }

  Widget _buildEventoTile(
      BuildContext context, WidgetRef ref, EventoLocal evento) {
    final isExecutado = evento.status == 'EXECUTADO';
    return DeFuloCard(
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child:
                const Icon(Icons.event, color: AppTheme.primaryGreen, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(evento.tipo,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  '${evento.dataEvento.day}/${evento.dataEvento.month}/${evento.dataEvento.year}',
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textLight),
                ),
              ],
            ),
          ),
          StatusBadge(
            label: isExecutado ? 'Executado' : 'Pendente',
            backgroundColor:
                (isExecutado ? AppTheme.successGreen : AppTheme.accentAmber)
                    .withOpacity(0.1),
            textColor:
                isExecutado ? AppTheme.successGreen : AppTheme.accentAmber,
          ),
          IconButton(
            tooltip: 'Excluir evento',
            icon: const Icon(Icons.delete_outline,
                size: 20, color: AppTheme.textLight),
            onPressed: () => _excluirEvento(context, ref, evento),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: AppTheme.textLight, fontSize: 12)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
