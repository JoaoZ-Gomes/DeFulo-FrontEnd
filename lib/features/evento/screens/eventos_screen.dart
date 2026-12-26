import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../talhao/model/talhao_repository.dart';
import '../../talhao/providers/talhao_providers.dart';
import '../model/evento_repository.dart';
import '../providers/evento_providers.dart';
import 'novo_evento_screen.dart';

/// Tela de Eventos.
///
/// Se [talhaoId] for informado, mostra apenas os eventos daquele talhão.
/// Caso contrário, mostra todos os eventos cadastrados (aba principal).
class EventosScreen extends ConsumerStatefulWidget {
  final int? talhaoId;

  const EventosScreen({Key? key, this.talhaoId}) : super(key: key);

  @override
  ConsumerState<EventosScreen> createState() => _EventosScreenState();
}

class _EventosScreenState extends ConsumerState<EventosScreen> {
  @override
  Widget build(BuildContext context) {
    final eventosAsync = widget.talhaoId != null
        ? ref.watch(eventosPorTalhaoProvider(widget.talhaoId!))
        : ref.watch(todosEventosProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eventos'),
      ),
      body: eventosAsync.when(
        loading: () => const LoadingState(message: 'Carregando eventos...'),
        error: (e, _) =>
            ErrorState(message: 'Não foi possível carregar os eventos.\n$e'),
        data: (eventos) {
          if (eventos.isEmpty) {
            return EmptyState(
              icon: Icons.event_note,
              title: 'Nenhum evento registrado',
              message: 'Comece registrando o primeiro evento de manejo',
              actionLabel: 'Criar Evento',
              onAction: () => _abrirNovoEvento(context),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              if (widget.talhaoId != null) {
                ref.invalidate(eventosPorTalhaoProvider(widget.talhaoId!));
              } else {
                ref.invalidate(todosEventosProvider);
              }
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: eventos.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildEventoCard(context, eventos[index]),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirNovoEvento(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _abrirNovoEvento(BuildContext context) async {
    if (widget.talhaoId != null) {
      final talhao =
          await ref.read(talhaoPorIdProvider(widget.talhaoId!).future);
      if (talhao != null && context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => NovoEventoScreen(talhao: talhao)),
        );
      }
      return;
    }

    final talhoes = await ref.read(todosTalhoesProvider.future);
    if (talhoes.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Cadastre um talhão antes de registrar um evento.')),
        );
      }
      return;
    }

    if (!context.mounted) return;
    final selecionado = await showModalBottomSheet<TalhaoLocal>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Selecione o talhão',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            ...talhoes.map(
              (t) => ListTile(
                leading: const Icon(Icons.grid_on, color: AppTheme.accentAmber),
                title: Text(t.nome),
                subtitle: Text(t.culturaAtual ?? ''),
                onTap: () => Navigator.of(context).pop(t),
              ),
            ),
          ],
        ),
      ),
    );

    if (selecionado != null && context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => NovoEventoScreen(talhao: selecionado)),
      );
    }
  }

  Future<void> _marcarExecutado(EventoLocal evento) async {
    final repo = await ref.read(eventoRepositoryProvider.future);
    await repo.marcarComoExecutado(evento.id!);
  }

  Widget _buildEventoCard(BuildContext context, EventoLocal evento) {
    final isExecutado = evento.status == 'EXECUTADO';

    return DeFuloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTipoLabel(evento.tipo),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatarData(evento.dataEvento),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: isExecutado ? 'Executado' : 'Pendente',
                backgroundColor: isExecutado
                    ? AppTheme.successGreen.withOpacity(0.1)
                    : AppTheme.accentAmber.withOpacity(0.1),
                textColor:
                    isExecutado ? AppTheme.successGreen : AppTheme.accentAmber,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Descrição
          if (evento.descricao != null && evento.descricao!.isNotEmpty) ...[
            Text(
              evento.descricao!,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Ícone e tipo de evento
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _getTipoIcon(evento.tipo),
                  color: AppTheme.primaryGreen,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Responsável',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        evento.responsavel ?? 'Não informado',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Ações
          Row(
            children: [
              if (!isExecutado)
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _marcarExecutado(evento),
                    child: const Text('Marcar Executado'),
                  ),
                ),
              if (!isExecutado) const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => NovoEventoScreen.editar(evento: evento),
                      ),
                    );
                  },
                  child: const Text('Detalhes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getTipoLabel(String tipo) {
    return switch (tipo) {
      'PULVERIZACAO' => 'Pulverização',
      'ADUBACAO' => 'Adubação',
      'IRRIGACAO' => 'Irrigação',
      'PLANTIO' => 'Plantio',
      'COLHEITA' => 'Colheita',
      'CAPINA' => 'Capina',
      _ => tipo,
    };
  }

  IconData _getTipoIcon(String tipo) {
    return switch (tipo) {
      'PULVERIZACAO' => Icons.sanitizer,
      'ADUBACAO' => Icons.spa,
      'IRRIGACAO' => Icons.water_drop,
      'PLANTIO' => Icons.eco,
      'COLHEITA' => Icons.agriculture,
      'CAPINA' => Icons.nature,
      _ => Icons.event,
    };
  }

  String _formatarData(DateTime data) {
    return '${data.day}/${data.month}/${data.year} às ${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}';
  }
}
