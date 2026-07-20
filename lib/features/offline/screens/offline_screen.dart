import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';

/// Tela especial offline exibida automaticamente quando o app perde conexão.
/// 
/// Funcionalidades:
/// - Indicação visual clara de ausência de internet
/// - Exibição de dados locais disponíveis (Drift)
/// - Contagem de itens pendentes de sincronização
/// - Botão de tentativa manual de reconexão
/// - Fecha automaticamente quando a conexão é restabelecida
class OfflineScreen extends ConsumerStatefulWidget {
  const OfflineScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends ConsumerState<OfflineScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isReconnecting = false;

  @override
  void initState() {
    super.initState();
    // Animação pulse no ícone de sem conexão
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  /// Tenta reconectar chamando o ConnectivityService
  Future<void> _tryReconnect() async {
    setState(() => _isReconnecting = true);

    try {
      final service = ref.read(connectivityServiceProvider);
      // isConnectedQuick faz verificação rápida de hardware
      final connected = await service.isConnectedQuick();

      if (connected && mounted) {
        // Se o hardware está conectado, a verificação completa será
        // disparada automaticamente pelo listener do ConnectivityService.
        // O ConnectivityWrapper fará o pop quando receber o evento online.
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.wifi, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('Verificando conexão...'),
              ],
            ),
            backgroundColor: AppTheme.accentAmber,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.wifi_off, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text('Sem conexão disponível. Tente novamente.'),
              ],
            ),
            backgroundColor: AppTheme.alertRed,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Erro ao verificar conexão: $e'),
            backgroundColor: AppTheme.alertRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isReconnecting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Impede que o usuário saia da tela offline manualmente (só sai via reconexão)
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.backgroundWhite,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                const SizedBox(height: 32),

                // ── Header com ícone animado ──
                _buildHeader(),
                const SizedBox(height: 32),

                // ── Card de Status ──
                _buildStatusCard(),
                const SizedBox(height: 16),

                // ── Dados Locais Disponíveis ──
                _buildLocalDataSection(),
                const SizedBox(height: 16),

                // ── Itens Pendentes de Sincronização ──
                _buildPendingSyncSection(),
                const SizedBox(height: 24),

                // ── Botão de Reconexão ──
                _buildReconnectButton(),
                const SizedBox(height: 16),

                // ── Dica ──
                _buildHelpTip(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Ícone com animação pulse
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.alertOrange.withOpacity(0.12),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.alertOrange.withOpacity(0.15),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.wifi_off_rounded,
                  size: 48,
                  color: AppTheme.alertOrange,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        const Text(
          'Você está sem internet',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'O DeFulo continua funcionando!\nSeus dados estão salvos localmente.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textLight,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Card(
      elevation: 0,
      color: AppTheme.alertOrange.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: AppTheme.alertOrange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.alertOrange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: AppTheme.alertOrange,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Modo Offline Ativo',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Operações serão sincronizadas ao reconectar',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalDataSection() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.storage_rounded,
                    color: AppTheme.primaryGreen,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Dados Locais Disponíveis',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // TODO: Conectar ao Drift para obter contagens reais
            // Exemplo: ref.watch(localFazendasCountProvider)
            _buildLocalDataRow(
              icon: Icons.location_city,
              label: 'Fazendas',
              count: '—',
              color: AppTheme.primaryGreen,
            ),
            const Divider(height: 16),
            _buildLocalDataRow(
              icon: Icons.agriculture,
              label: 'Talhões',
              count: '—',
              color: AppTheme.accentAmber,
            ),
            const Divider(height: 16),
            _buildLocalDataRow(
              icon: Icons.event,
              label: 'Eventos',
              count: '—',
              color: AppTheme.successGreen,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalDataRow({
    required IconData icon,
    required String label,
    required String count,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textDark,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            count,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingSyncSection() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.accentAmber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.sync_rounded,
                    color: AppTheme.accentAmber,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Pendentes de Sincronização',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // TODO: Conectar ao SyncStateNotifier / Drift
            // Exemplo: ref.watch(pendingItemsCountProvider)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.backgroundWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.dividerGrey),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.hourglass_empty_rounded,
                    size: 18,
                    color: AppTheme.textLight,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Nenhuma operação pendente',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Último sync
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: AppTheme.textLight,
                ),
                const SizedBox(width: 4),
                Text(
                  // TODO: Conectar ao lastSyncTimeProvider
                  'Última sincronização: —',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReconnectButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _isReconnecting ? null : _tryReconnect,
        icon: _isReconnecting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.refresh_rounded),
        label: Text(
          _isReconnecting ? 'Verificando...' : 'Tentar Reconectar',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildHelpTip() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.primaryGreen.withOpacity(0.15),
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 20,
            color: AppTheme.primaryGreen,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Dica: Verifique se o Wi-Fi ou os dados móveis estão ativados nas configurações do dispositivo.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textLight,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Builder animado auxiliar para a animação pulse
class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;

  const AnimatedBuilder({
    Key? key,
    required Animation<double> animation,
    required this.builder,
  }) : super(key: key, listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, null);
  }
}
