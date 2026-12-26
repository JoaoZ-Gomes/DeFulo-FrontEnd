import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database.dart';
import '../../../shared/sincronizar.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../model/inspecao_model.dart';
import '../providers/inspecao_providers.dart';
import 'inspecao_form_screen.dart';

// ============================================================================
// TELA: Caderno de Laudos — Lista de Inspeções Fitossanitárias
// ============================================================================

/// Painel principal do Caderno de Monitoramento Fitossanitário.
///
/// Exibe todos os laudos salvos localmente com indicador visual de
/// sincronização (ícone de nuvem). O agrônomo pode identificar rapidamente
/// quais laudos ainda precisam de internet para serem enviados ao servidor.
class LaudosListScreen extends ConsumerWidget {
  /// Se fornecido, filtra os laudos por talhão específico.
  final int? talhaoId;
  final String? talhaoNome;

  const LaudosListScreen({
    Key? key,
    this.talhaoId,
    this.talhaoNome,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Escolhe o provider correto baseado em se há filtro por talhão
    final inspecoesAsync = talhaoId != null
        ? ref.watch(inspecoesPorTalhaoProvider(talhaoId!))
        : ref.watch(todasInspecoesProvider);

    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: _buildAppBar(context),
      body: inspecoesAsync.when(
        loading: () =>
            const LoadingState(message: 'Carregando caderno de campo...'),
        error: (e, _) => ErrorState(
          message: 'Erro ao carregar laudos: $e',
          onRetry: () => ref.refresh(todasInspecoesProvider),
        ),
        data: (inspecoes) => inspecoes.isEmpty
            ? _buildEmptyState(context)
            : _buildLista(context, ref, inspecoes),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navegarParaFormulario(context),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_chart),
        label: const Text(
          'Nova Inspeção',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.primaryGreen,
      foregroundColor: Colors.white,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Caderno de Campo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (talhaoNome != null)
            Text(
              talhaoNome!,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
        ],
      ),
      actions: [
        // Ícone de legenda do status de sync
        IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'Legenda de sincronização',
          onPressed: () => _mostrarLegenda(context),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EmptyState(
      icon: Icons.biotech,
      title: 'Nenhum laudo registrado',
      message: 'Realize a primeira inspeção fitossanitária do talhão. '
          'Os dados são salvos localmente — funciona sem internet.',
      actionLabel: 'Nova Inspeção',
      onAction: () => _navegarParaFormulario(context),
    );
  }

  Widget _buildLista(
    BuildContext context,
    WidgetRef ref,
    List<InspecoesCampoLocalData> inspecoes,
  ) {
    return RefreshIndicator(
      color: AppTheme.primaryGreen,
      onRefresh: () => sincronizarAgora(context, ref),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), // Espaço para FAB
        itemCount: inspecoes.length,
        itemBuilder: (context, index) {
          return _LaudoCard(
            inspecao: inspecoes[index],
            onTap: () {
              // TODO: Navegar para detalhes do laudo
            },
          );
        },
      ),
    );
  }

  void _navegarParaFormulario(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => InspecaoFormScreen(
          talhaoId: talhaoId,
        ),
      ),
    );
  }

  void _mostrarLegenda(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Status de Sincronização'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LegendaItem(
              icon: Icons.cloud_done,
              color: AppTheme.successGreen,
              label: 'Sincronizado',
              descricao: 'Laudo enviado ao servidor com sucesso.',
            ),
            const SizedBox(height: 12),
            _LegendaItem(
              icon: Icons.cloud_upload,
              color: AppTheme.accentAmber,
              label: 'Aguardando envio',
              descricao:
                  'Salvo localmente. Será enviado quando houver internet.',
            ),
            const SizedBox(height: 12),
            _LegendaItem(
              icon: Icons.cloud_off,
              color: AppTheme.alertRed,
              label: 'Erro de sincronização',
              descricao: 'Falhou ao enviar. Será reintentado automaticamente.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// WIDGET: Card de Laudo Individual
// ---------------------------------------------------------------------------

class _LaudoCard extends StatelessWidget {
  final InspecoesCampoLocalData inspecao;
  final VoidCallback onTap;

  const _LaudoCard({required this.inspecao, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final nivelInfestacao =
        NivelInfestacao.fromString(inspecao.nivelInfestacao);
    final estagioFenologico =
        EstagioFenologico.fromString(inspecao.estagioFenologico);

    // Decodifica pragas para exibir resumo
    List<String> pragas = [];
    try {
      final decoded = jsonDecode(inspecao.pragas);
      if (decoded is List) pragas = decoded.cast<String>();
    } catch (_) {}

    final resumoPragas = pragas.isEmpty
        ? 'Nenhuma praga registrada'
        : pragas.length == 1
            ? pragas.first
            : '${pragas.first} +${pragas.length - 1} outra(s)';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DeFuloCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------------------------------------------------------------
            // CABEÇALHO: Data + Ícone de sync
            // ----------------------------------------------------------------
            Row(
              children: [
                Expanded(
                  child: Text(
                    _formatarData(inspecao.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textLight,
                    ),
                  ),
                ),
                _SyncStatusIcon(status: inspecao.statusSync),
              ],
            ),
            const SizedBox(height: 12),

            // ----------------------------------------------------------------
            // ESTÁGIO FENOLÓGICO + NÍVEL DE INFESTAÇÃO
            // ----------------------------------------------------------------
            Row(
              children: [
                // Estágio fenológico
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(estagioFenologico.emoji,
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 6),
                      Text(
                        estagioFenologico.label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Nível de infestação — cor semântica agronômica
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Color(nivelInfestacao.colorValue).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '⚠ ${nivelInfestacao.label}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(nivelInfestacao.colorValue),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ----------------------------------------------------------------
            // PRAGAS DETECTADAS
            // ----------------------------------------------------------------
            Row(
              children: [
                const Icon(Icons.bug_report,
                    size: 16, color: AppTheme.textLight),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    resumoPragas,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            // ----------------------------------------------------------------
            // OBSERVAÇÕES TÉCNICAS (se existirem)
            // ----------------------------------------------------------------
            if (inspecao.observacoesTecnicas != null &&
                inspecao.observacoesTecnicas!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                inspecao.observacoesTecnicas!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textLight,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            // ----------------------------------------------------------------
            // RODAPÉ: GPS + Foto
            // ----------------------------------------------------------------
            if (inspecao.latitude != null ||
                inspecao.fotoPathLocal != null) ...[
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppTheme.dividerGrey),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (inspecao.latitude != null) ...[
                    const Icon(Icons.gps_fixed,
                        size: 14, color: AppTheme.primaryGreen),
                    const SizedBox(width: 4),
                    const Text(
                      'GPS capturado',
                      style: TextStyle(fontSize: 11, color: AppTheme.textLight),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (inspecao.fotoPathLocal != null) ...[
                    const Icon(Icons.photo_camera,
                        size: 14, color: AppTheme.primaryGreen),
                    const SizedBox(width: 4),
                    const Text(
                      'Foto anexada',
                      style: TextStyle(fontSize: 11, color: AppTheme.textLight),
                    ),
                  ],
                ],
              ),
            ],

            // Alerta de nível crítico — chama atenção do agrônomo na lista
            if (nivelInfestacao == NivelInfestacao.critico ||
                nivelInfestacao == NivelInfestacao.alto) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.alertRed.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppTheme.alertRed.withOpacity(0.3),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber,
                        size: 14, color: AppTheme.alertRed),
                    SizedBox(width: 6),
                    Text(
                      'Nível de ação atingido — intervenção recomendada',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.alertRed,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatarData(String isoString) {
    try {
      final data = DateTime.parse(isoString).toLocal();
      return '${data.day.toString().padLeft(2, '0')}/'
          '${data.month.toString().padLeft(2, '0')}/'
          '${data.year}  '
          '${data.hour.toString().padLeft(2, '0')}:'
          '${data.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoString;
    }
  }
}

// ---------------------------------------------------------------------------
// WIDGET: Ícone de Status de Sincronização
// ---------------------------------------------------------------------------

/// Ícone animado que representa o estado de sincronização do laudo.
///
/// - 🟢 cloud_done: Sincronizado com o servidor
/// - 🟡 cloud_upload (pulsante): Aguardando internet para enviar
/// - 🔴 cloud_off: Falhou na sincronização
class _SyncStatusIcon extends StatefulWidget {
  final String status;

  const _SyncStatusIcon({required this.status});

  @override
  State<_SyncStatusIcon> createState() => _SyncStatusIconState();
}

class _SyncStatusIconState extends State<_SyncStatusIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    // Anima apenas quando PENDING — indica que está "respirando" esperando sync
    if (widget.status == 'PENDING') {
      _animController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.status) {
      case 'SYNCED':
        return Tooltip(
          message: 'Sincronizado com o servidor',
          child: Icon(Icons.cloud_done, color: AppTheme.successGreen, size: 20),
        );

      case 'ERROR':
        return Tooltip(
          message: 'Erro na sincronização',
          child: Icon(Icons.cloud_off, color: AppTheme.alertRed, size: 20),
        );

      case 'PENDING':
      default:
        return Tooltip(
          message: 'Aguardando conexão para sincronizar',
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: const Icon(
              Icons.cloud_upload,
              color: AppTheme.accentAmber,
              size: 20,
            ),
          ),
        );
    }
  }
}

// ---------------------------------------------------------------------------
// WIDGET: Item de Legenda
// ---------------------------------------------------------------------------

class _LegendaItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String descricao;

  const _LegendaItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.descricao,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                descricao,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
