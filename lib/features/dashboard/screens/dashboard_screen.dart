import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/providers/sync_status_provider.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/sync/engine/sync_engine.dart';
import 'package:defulo/core/sync/sync_providers.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/connectivity_banner.dart';
import 'package:defulo/shared/widgets/common_widgets.dart';
import '../../fazenda/model/fazenda_repository.dart';
import '../../fazenda/providers/fazenda_providers.dart';
import '../../fazenda/screens/fazenda_detail_screen.dart';
import '../../fazenda/screens/fazendas_screen.dart';
import '../../evento/model/evento_repository.dart';
import '../../evento/providers/evento_providers.dart';
import '../../evento/screens/eventos_screen.dart';
import '../../talhao/providers/talhao_providers.dart';
import '../../usuario/screens/perfil_screen.dart';

/// Dashboard principal
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DeFulo'),
        elevation: 0,
        actions: [
          // Indicador de status de conectividade
          const ConnectivityBanner(),
          IconButton(
            icon: const Icon(Icons.person_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PerfilScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => sincronizarAgora(context, ref),
        child: _buildHomeTab(),
      ),
    );
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            const Text(
              'Olá, Produtor!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Hoje é ${DateTime.now().day} de ${_getMonthName(DateTime.now().month)}',
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textLight,
              ),
            ),
            const SizedBox(height: 24),

            // Status de Sincronização
            _buildSyncStatusCard(),
            const SizedBox(height: 16),

            // Quick Stats
            _buildQuickStats(),
            const SizedBox(height: 24),

            // Fazendas Recentes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Suas Fazendas',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const FazendasScreen()),
                    );
                  },
                  child: const Text('Ver todas'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildFazendasList(),
            const SizedBox(height: 24),

            // Eventos Recentes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Eventos Recentes',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const EventosScreen()),
                    );
                  },
                  child: const Text('Ver todos'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildEventosList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncStatusCard() {
    final pendingAsync = ref.watch(pendingSyncCountProvider);
    final lastSyncAsync = ref.watch(lastSyncTimestampProvider);

    final pending = pendingAsync.valueOrNull ?? 0;
    final expirou =
        ref.watch(authStateProvider).valueOrNull?.sessaoExpirada ?? false;
    final sincronizando =
        ref.watch(estadoDoSyncProvider).valueOrNull == SyncEngineState.syncing;
    final sincronizado = pending == 0 && !expirou;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: sincronizando ? null : () => sincronizarAgora(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (sincronizado
                          ? AppTheme.successGreen
                          : AppTheme.accentAmber)
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  sincronizado ? Icons.cloud_done : Icons.cloud_upload_outlined,
                  color: sincronizado
                      ? AppTheme.successGreen
                      : AppTheme.accentAmber,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sincronização',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    lastSyncAsync.when(
                      data: (dt) => Text(
                        expirou
                            ? 'Sua sessão expirou. Toque para entrar de novo.'
                            : sincronizando
                                ? 'Sincronizando...'
                                : sincronizado
                                    ? (dt != null
                                        ? 'Última sincronização: ${_formatDateTime(dt.toLocal())}'
                                        : 'Ainda não sincronizado')
                                    : '$pending ${pending == 1 ? 'alteração pendente' : 'alterações pendentes'}',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.textLight),
                      ),
                      loading: () => const Text('Verificando...',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textLight)),
                      error: (_, __) => const Text(
                          'Erro ao verificar sincronização',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textLight)),
                    ),
                  ],
                ),
              ),
              Icon(
                sincronizado ? Icons.check_circle : Icons.schedule,
                color:
                    sincronizado ? AppTheme.successGreen : AppTheme.accentAmber,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final fazendasAsync = ref.watch(todasFazendasProvider);
    final talhoesAsync = ref.watch(todosTalhoesProvider);
    final eventosAsync = ref.watch(todosEventosProvider);

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Fazendas',
            value: '${fazendasAsync.valueOrNull?.length ?? 0}',
            icon: Icons.location_city,
            color: AppTheme.primaryGreen,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'Talhões',
            value: '${talhoesAsync.valueOrNull?.length ?? 0}',
            icon: Icons.agriculture,
            color: AppTheme.accentAmber,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'Eventos',
            value: '${eventosAsync.valueOrNull?.length ?? 0}',
            icon: Icons.event,
            color: AppTheme.successGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFazendasList() {
    final fazendasAsync = ref.watch(todasFazendasProvider);

    return fazendasAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: LoadingState(),
      ),
      error: (e, _) => ErrorState(message: 'Erro ao carregar fazendas.\n$e'),
      data: (fazendas) {
        if (fazendas.isEmpty) {
          return EmptyState(
            icon: Icons.location_city_outlined,
            title: 'Nenhuma fazenda ainda',
            message: 'Cadastre sua primeira fazenda para começar.',
            actionLabel: 'Nova Fazenda',
            onAction: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FazendasScreen()),
              );
            },
          );
        }

        final recentes = fazendas.take(3).toList();
        return Column(
          children: recentes
              .map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildFazendasListItem(f),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildFazendasListItem(FazendaLocal fazenda) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => FazendaDetailScreen(fazendaId: fazenda.id!)),
        );
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_city,
                  color: AppTheme.primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fazenda.nome,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 12,
                          color: AppTheme.textLight,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            fazenda.localizacao ?? 'Local não informado',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textLight,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${fazenda.areaTotal?.toStringAsFixed(0) ?? '0'} ha',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventosList() {
    final eventosAsync = ref.watch(todosEventosProvider);

    return eventosAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: LoadingState(),
      ),
      error: (e, _) => ErrorState(message: 'Erro ao carregar eventos.\n$e'),
      data: (eventos) {
        if (eventos.isEmpty) {
          return const EmptyState(
            icon: Icons.event_note,
            title: 'Nenhum evento ainda',
            message: 'Os eventos de manejo registrados aparecerão aqui.',
          );
        }

        final recentes = eventos.take(3).toList();
        return Column(
          children: recentes
              .map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildEventosListItem(e),
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildEventosListItem(EventoLocal evento) {
    final isSync = evento.status == 'EXECUTADO';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.accentAmber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.event,
                color: AppTheme.accentAmber,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getTipoLabel(evento.tipo),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${evento.dataEvento.day}/${evento.dataEvento.month}/${evento.dataEvento.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSync
                    ? AppTheme.successGreen.withOpacity(0.1)
                    : AppTheme.accentAmber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                isSync ? 'Executado' : 'Pendente',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSync ? AppTheme.successGreen : AppTheme.accentAmber,
                ),
              ),
            ),
          ],
        ),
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

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} às ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _getMonthName(int month) {
    const months = [
      'janeiro',
      'fevereiro',
      'março',
      'abril',
      'maio',
      'junho',
      'julho',
      'agosto',
      'setembro',
      'outubro',
      'novembro',
      'dezembro'
    ];
    return months[month - 1];
  }
}
