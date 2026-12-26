import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/providers/sync_status_provider.dart';
import 'package:defulo/features/inspecao/screens/inspecao_form_screen.dart';
import 'package:defulo/features/inspecao/screens/laudos_list_screen.dart';

// ============================================================================
// PROVIDERS DE CONTAGEM LOCAL — alimentam a OfflineScreen com dados reais
// ============================================================================

/// Conta quantas fazendas existem no banco local.
final localFazendasCountProvider = FutureProvider<int>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  final list = await db.select(db.fazendasLocal).get();
  return list.length;
});

/// Conta quantos talhões existem no banco local.
final localTalhoesCountProvider = FutureProvider<int>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  final list = await db.select(db.talhoesLocal).get();
  return list.length;
});

/// Conta quantos laudos de inspeção existem localmente.
final localInspecoesCountProvider = FutureProvider<int>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  final list = await db.select(db.inspecoesCampoLocal).get();
  return list.length;
});

/// Conta quantos itens aguardam sync — alias local para [pendingSyncCountProvider].
final pendingQueueCountProvider = pendingSyncCountProvider;

/// Timestamp da última sincronização — alias local para [lastSyncTimestampProvider].
final lastSyncTimeProvider = lastSyncTimestampProvider;

// ============================================================================
// OFFLINE SCREEN — Modo Campo Local-First
// ============================================================================

/// Tela de status offline do DeFulo.
///
/// IMPORTANTE — Filosofia Local-First:
/// Esta tela NÃO bloqueia o uso do aplicativo. Ela é um painel informativo
/// que o agrônomo pode acessar voluntariamente (via banner ou notificação)
/// para ver o status dos dados locais e da fila de sincronização.
///
/// As funcionalidades principais (inspeção, laudos) continuam acessíveis
/// mesmo sem internet, pois o Drift (SQLite) é a fonte de verdade local.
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
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _tryReconnect() async {
    setState(() => _isReconnecting = true);
    try {
      await sincronizarAgora(context, ref);
    } finally {
      if (mounted) setState(() => _isReconnecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Permite pop — o agrônomo decide quando voltar
    return Scaffold(
      backgroundColor: const Color(0xFF1A2E1A), // Verde escuro campo
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A2E1A),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Status do Campo',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          // Badge de modo offline
          if (!(ref.watch(connectivityStatusProvider).valueOrNull ?? false))
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.accentAmber.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppTheme.accentAmber.withOpacity(0.5)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.wifi_off_rounded,
                      size: 13, color: AppTheme.accentAmber),
                  SizedBox(width: 5),
                  Text(
                    'OFFLINE',
                    style: TextStyle(
                      color: AppTheme.accentAmber,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
        ],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Hero visual ──
            _buildHero(),

            // ── Cards brancos com dados reais ──
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Ação principal ──
                    _buildActionHero(context),
                    const SizedBox(height: 20),

                    // ── Dados locais ──
                    _buildLocalDataCard(),
                    const SizedBox(height: 16),

                    // ── Fila de sync ──
                    _buildSyncQueueCard(),
                    const SizedBox(height: 20),

                    // ── Botão de reconectar ──
                    _buildReconnectButton(),
                    const SizedBox(height: 16),

                    // ── Dica técnica ──
                    _buildTip(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HERO — parte superior verde escura com ícone animado
  // ---------------------------------------------------------------------------

  Widget _buildHero() {
    return Container(
      color: const Color(0xFF1A2E1A),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
      child: Column(
        children: [
          // Ícone pulsante
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) => Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accentAmber.withOpacity(0.12),
                  border: Border.all(
                    color: AppTheme.accentAmber.withOpacity(0.35),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentAmber.withOpacity(0.2),
                      blurRadius: 32,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.agriculture_rounded,
                  size: 52,
                  color: AppTheme.accentAmber,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Modo Campo Ativo',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Seus dados estão seguros no dispositivo.\nTodos os laudos serão enviados ao reconectar.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF9DC89A),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // AÇÃO PRINCIPAL — atalho rápido para inspeção no campo
  // ---------------------------------------------------------------------------

  Widget _buildActionHero(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const InspecaoFormScreen(),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2D5A27), Color(0xFF3D7A34)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryGreen.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.add_chart_rounded, color: Colors.white, size: 34),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nova Inspeção Fitossanitária',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Funciona 100% sem internet • Salvo localmente',
                    style: TextStyle(
                      color: Color(0xFFB9E0B7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                color: Color(0xFFB9E0B7), size: 16),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DADOS LOCAIS — contagens reais do Drift
  // ---------------------------------------------------------------------------

  Widget _buildLocalDataCard() {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeader(
            icon: Icons.storage_rounded,
            iconColor: AppTheme.primaryGreen,
            title: 'Dados no Dispositivo',
            subtitle: 'Disponíveis sem internet',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildFazendasChip()),
              const SizedBox(width: 12),
              Expanded(child: _buildTalhoesChip()),
              const SizedBox(width: 12),
              Expanded(child: _buildInspecoesChip()),
            ],
          ),
          const SizedBox(height: 16),
          // Botão para ver todos os laudos
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LaudosListScreen()),
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
                border:
                    Border.all(color: AppTheme.primaryGreen.withOpacity(0.2)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book_rounded,
                      size: 16, color: AppTheme.primaryGreen),
                  SizedBox(width: 8),
                  Text(
                    'Ver Caderno de Campo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: AppTheme.primaryGreen),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFazendasChip() {
    final async = ref.watch(localFazendasCountProvider);
    return _countChipWidget(
        async, Icons.location_city_rounded, 'Fazendas', AppTheme.primaryGreen);
  }

  Widget _buildTalhoesChip() {
    final async = ref.watch(localTalhoesCountProvider);
    return _countChipWidget(
        async, Icons.grass_rounded, 'Talhões', AppTheme.accentAmber);
  }

  Widget _buildInspecoesChip() {
    final async = ref.watch(localInspecoesCountProvider);
    return _countChipWidget(
        async, Icons.biotech_rounded, 'Laudos', AppTheme.secondaryBrown);
  }

  Widget _countChipWidget(
      AsyncValue<int> async, IconData icon, String label, Color color) {
    final count = async.when(
      data: (n) => '$n',
      loading: () => '...',
      error: (_, __) => '—',
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 6),
          Text(
            count,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.textLight,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FILA DE SYNC — quantos itens aguardam envio
  // ---------------------------------------------------------------------------

  Widget _buildSyncQueueCard() {
    final pendingAsync = ref.watch(pendingQueueCountProvider);
    final lastSyncAsync = ref.watch(lastSyncTimeProvider);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeader(
            icon: Icons.sync_rounded,
            iconColor: AppTheme.accentAmber,
            title: 'Fila de Sincronização',
            subtitle: 'Enviado ao servidor quando conectar',
          ),
          const SizedBox(height: 16),

          // Contador de pendentes
          pendingAsync.when(
            data: (count) => _buildSyncStatus(count),
            loading: () => const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.accentAmber,
                ),
              ),
            ),
            error: (_, __) => const Text('Erro ao carregar fila'),
          ),

          ..._buildRecusados(),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 12),

          // Último sync
          lastSyncAsync.when(
            data: (dt) => Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 14, color: AppTheme.textLight),
                const SizedBox(width: 6),
                Text(
                  dt != null
                      ? 'Última sync: ${_formatDateTime(dt.toLocal())}'
                      : 'Nunca sincronizado',
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textLight),
                ),
              ],
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  /// O que o servidor recusou e por quê.
  List<Widget> _buildRecusados() {
    final itens = ref.watch(itensRecusadosProvider).valueOrNull ?? const [];
    return [
      for (final item in itens.take(5))
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            '${_nomeDoTipo(item.entityType)}: ${item.errorMessage ?? 'recusado pelo servidor.'}',
            style: const TextStyle(fontSize: 12, color: AppTheme.alertRed),
          ),
        ),
      if (itens.length > 5)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text('e mais ${itens.length - 5}',
              style: const TextStyle(fontSize: 12, color: AppTheme.alertRed)),
        ),
    ];
  }

  static String _nomeDoTipo(String tipo) => switch (tipo.toUpperCase()) {
        'FAZENDA' => 'Fazenda',
        'TALHAO' => 'Talhão',
        'EVENTO' => 'Evento',
        _ => 'Laudo',
      };

  Widget _buildSyncStatus(int count) {
    if (count == 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: AppTheme.successGreen.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.successGreen.withOpacity(0.2)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded,
                size: 18, color: AppTheme.successGreen),
            SizedBox(width: 8),
            Text(
              'Tudo sincronizado',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.successGreen,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: AppTheme.accentAmber.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.accentAmber.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_upload_rounded,
              size: 20, color: AppTheme.accentAmber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count ${count == 1 ? 'item aguarda' : 'itens aguardam'} envio',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.accentAmber,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentAmber,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BOTÃO DE RECONECTAR
  // ---------------------------------------------------------------------------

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
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.refresh_rounded, size: 20),
        label: Text(
          _isReconnecting ? 'Sincronizando...' : 'Sincronizar agora',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DICA LOCAL-FIRST
  // ---------------------------------------------------------------------------

  Widget _buildTip() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGreen.withOpacity(0.12)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded,
              size: 20, color: AppTheme.primaryGreen),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Dica: Você pode continuar registrando laudos e inspeções normalmente. '
              'O DeFulo é projetado para o campo — os dados são salvos no dispositivo '
              'e enviados automaticamente quando a internet for restaurada.',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textLight,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------------------

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}  '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }
}

// ============================================================================
// WIDGETS AUXILIARES INTERNOS
// ============================================================================

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _CardHeader({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: AppTheme.textLight),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
