import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../shared/widgets/sem_permissao.dart';
import '../model/inspecao_model.dart';
import '../providers/inspecao_providers.dart';
import '../../fazenda/providers/fazenda_providers.dart';
import '../../talhao/model/talhao_repository.dart';
import '../../talhao/providers/talhao_providers.dart';

// ============================================================================
// TELA: Formulário de Inspeção Fitossanitária
// ============================================================================

/// Formulário técnico de campo para registro de laudos fitossanitários.
///
/// Design principles para uso ao ar livre:
/// - Alto contraste (fundo branco, texto escuro, bordas nítidas)
/// - Elementos grandes e tocáveis (mínimo 48px de área de toque)
/// - Feedback tátil e visual imediato
/// - Formulário dividido em seções lógicas para agilidade em campo
///
/// Fluxo Local-First:
/// Salvar → SQLite local (< 10ms) → UI liberada → SyncQueue → Backend (background)
class InspecaoFormScreen extends ConsumerStatefulWidget {
  /// ID do talhão pré-selecionado (se vier da tela de talhão)
  final int? talhaoId;

  const InspecaoFormScreen({Key? key, this.talhaoId}) : super(key: key);

  @override
  ConsumerState<InspecaoFormScreen> createState() => _InspecaoFormScreenState();
}

class _InspecaoFormScreenState extends ConsumerState<InspecaoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers de texto
  final _observacoesController = TextEditingController();
  final _prescricaoController = TextEditingController();

  // Seleções do formulário
  EstagioFenologico _estagioSelecionado = EstagioFenologico.vegetativo;
  NivelInfestacao _nivelSelecionado = NivelInfestacao.ausente;
  final Set<String> _pragasSelecionadas = {};

  /// Talhão escolhido aqui; sem escolha, vale o da tela anterior.
  TalhaoLocal? _talhaoEscolhido;

  @override
  void dispose() {
    _observacoesController.dispose();
    _prescricaoController.dispose();
    super.dispose();
  }

  /// Talhão do laudo. [talhoes] é null enquanto o banco local carrega.
  TalhaoLocal? _talhao(List<TalhaoLocal>? talhoes) =>
      _talhaoEscolhido ??
      talhoes?.where((t) => t.id == widget.talhaoId).firstOrNull;

  Future<void> _escolherTalhao(List<TalhaoLocal> talhoes) async {
    if (talhoes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre um talhão antes de fazer um laudo.')),
      );
      return;
    }
    final escolhido = await showModalBottomSheet<TalhaoLocal>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final t in talhoes)
              ListTile(
                title: Text(t.nome),
                subtitle: Text(_nomeDaFazenda(t.fazendaId)),
                onTap: () => Navigator.of(context).pop(t),
              ),
          ],
        ),
      ),
    );
    if (escolhido != null && mounted) {
      setState(() => _talhaoEscolhido = escolhido);
    }
  }

  String _nomeDaFazenda(int id) =>
      ref
          .read(todasFazendasProvider)
          .valueOrNull
          ?.where((f) => f.id == id)
          .firstOrNull
          ?.nome ??
      '';

  // ---------------------------------------------------------------------------
  // AÇÃO: Salvar Laudo (Local-First)
  // ---------------------------------------------------------------------------
  Future<void> _salvarLaudo() async {
    if (!_formKey.currentState!.validate()) return;

    if (_pragasSelecionadas.isEmpty &&
        _nivelSelecionado != NivelInfestacao.ausente) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠ Selecione ao menos uma praga para o nível informado.'),
          backgroundColor: AppTheme.accentAmber,
        ),
      );
      return;
    }

    final talhao = _talhao(ref.read(todosTalhoesProvider).valueOrNull);
    if (talhao == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione o talhão inspecionado.')),
      );
      return;
    }

    final agora = DateTime.now().toUtc();
    final inspecao = InspecaoLocal(
      fazendaId: talhao.fazendaId,
      talhaoId: talhao.id!,
      estagioFenologico: _estagioSelecionado,
      nivelInfestacao: _nivelSelecionado,
      pragas: _pragasSelecionadas.toList(),
      observacoesTecnicas: _observacoesController.text.trim().isEmpty
          ? null
          : _observacoesController.text.trim(),
      recomendacaoManejo: _prescricaoController.text.trim().isEmpty
          ? null
          : _prescricaoController.text.trim(),
      createdAt: agora,
      updatedAt: agora,
    );

    final notifier = ref.read(inspecaoFormProvider.notifier);
    final savedId = await notifier.salvar(inspecao);

    if (!mounted) return;

    if (savedId != null) {
      // Sucesso: laudo gravado localmente. Informa o agrônomo.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.cloud_upload, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Laudo salvo localmente. Será sincronizado quando '
                  'houver conexão.',
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.primaryGreen,
          duration: const Duration(seconds: 4),
        ),
      );
      Navigator.of(context).pop();
    } else {
      // Erro ao salvar
      final formState = ref.read(inspecaoFormProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(formState.errorMessage ?? 'Erro ao salvar laudo.'),
          backgroundColor: AppTheme.alertRed,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(authStateProvider).valueOrNull;
    if (!(usuario?.podeFazerLaudo ?? false)) {
      return const SemPermissao(
        titulo: 'Inspeção Fitossanitária',
        mensagem: 'Só engenheiros agrônomos registram laudos de inspeção.',
      );
    }

    // O formulário depende do banco local, que pode ainda estar abrindo.
    if (!ref.watch(inspecaoRepositoryProvider).hasValue) {
      return const Scaffold(body: LoadingState());
    }

    final formState = ref.watch(inspecaoFormProvider);
    ref.watch(todasFazendasProvider); // nomes mostrados junto dos talhões
    final talhoes = ref.watch(todosTalhoesProvider).valueOrNull;
    final talhao = _talhao(talhoes);

    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        title: const Text(
          'Nova Inspeção Fitossanitária',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed:
              formState.isLoading ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ----------------------------------------------------------------
            // SEÇÃO 1: Identificação do Local
            // ----------------------------------------------------------------
            _SectionHeader(
              numero: '01',
              titulo: 'Local da Inspeção',
              icone: Icons.location_on,
            ),
            const SizedBox(height: 12),

            // Info do talhão selecionado
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.06),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.primaryGreen.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.map, color: AppTheme.primaryGreen, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Talhão selecionado',
                          style: TextStyle(fontSize: 11, color: AppTheme.textLight),
                        ),
                        Text(
                          talhao == null
                              ? 'Nenhum'
                              : '${talhao.nome} · ${_nomeDaFazenda(talhao.fazendaId)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: talhoes == null ? null : () => _escolherTalhao(talhoes),
                    child: Text(talhao == null ? 'Escolher' : 'Trocar', style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // SEÇÃO 2: Estágio Fenológico
            // ----------------------------------------------------------------
            _SectionHeader(
              numero: '02',
              titulo: 'Estágio Fenológico',
              icone: Icons.spa,
            ),
            const SizedBox(height: 12),
            _buildEstagioFenologicoGrid(),
            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // SEÇÃO 3: Nível de Infestação
            // ----------------------------------------------------------------
            _SectionHeader(
              numero: '03',
              titulo: 'Nível de Infestação',
              icone: Icons.bar_chart,
            ),
            const SizedBox(height: 4),
            const Text(
              'Baseado na Escala Diagramática — ALTO/CRÍTICO = nível de ação',
              style: TextStyle(fontSize: 11, color: AppTheme.textLight),
            ),
            const SizedBox(height: 12),
            _buildNivelInfestacaoChips(),
            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // SEÇÃO 4: Pragas e Doenças Detectadas
            // ----------------------------------------------------------------
            _SectionHeader(
              numero: '04',
              titulo: 'Pragas / Doenças Detectadas',
              icone: Icons.bug_report,
            ),
            const SizedBox(height: 12),
            _buildPragasMultiSelect(),
            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // SEÇÃO 5: Observações Técnicas
            // ----------------------------------------------------------------
            _SectionHeader(
              numero: '05',
              titulo: 'Observações Técnicas',
              icone: Icons.notes,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _observacoesController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 15, color: AppTheme.textDark),
              decoration: InputDecoration(
                hintText: 'Descreva as condições observadas no campo: '
                    'distribuição espacial da praga, áreas críticas, '
                    'condições climáticas, etc.',
                hintStyle: const TextStyle(fontSize: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppTheme.primaryGreen,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // SEÇÃO 6: Prescrição Técnica de Manejo
            // ----------------------------------------------------------------
            _SectionHeader(
              numero: '06',
              titulo: 'Prescrição de Manejo',
              icone: Icons.assignment,
              badge: 'Recomendação Técnica',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _prescricaoController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 15, color: AppTheme.textDark),
              decoration: InputDecoration(
                hintText: 'Ex: Aplicar fungicida Azoxistrobina + Ciproconazol '
                    '300mL/ha quando lavoura estiver seca. Respeitar '
                    'carência de 14 dias. Monitorar 7 dias após aplicação.',
                hintStyle: const TextStyle(fontSize: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.secondaryBrown),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppTheme.secondaryBrown,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 24),

            // ----------------------------------------------------------------
            // SEÇÃO 7: Evidências (GPS + Foto)
            // ----------------------------------------------------------------
            _SectionHeader(
              numero: '07',
              titulo: 'Evidências de Campo',
              icone: Icons.camera_enhance,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                // Botão GPS
                Expanded(
                  child: _EvidenciaButton(
                    icone: Icons.gps_not_fixed,
                    label: 'Capturar GPS',
                    sublabel: 'Em breve disponível',
                    cor: AppTheme.textLight,
                    carregando: false,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Captura de GPS em breve.')),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Botão Foto (stub)
                Expanded(
                  child: _EvidenciaButton(
                    icone: Icons.photo_camera,
                    label: 'Adicionar Foto',
                    sublabel: 'Em breve disponível',
                    cor: AppTheme.textLight,
                    carregando: false,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '📷 Captura de foto será habilitada no próximo sprint.',
                          ),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // ----------------------------------------------------------------
            // BOTÕES DE AÇÃO
            // ----------------------------------------------------------------
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: formState.isLoading
                        ? null
                        : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      side: const BorderSide(color: AppTheme.primaryGreen),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: formState.isLoading ? null : _salvarLaudo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 52),
                    ),
                    child: formState.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_alt, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Salvar Laudo',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Nota de rodapé: reforça a proposta Local-First
            const Center(
              child: Text(
                '💾 Dados salvos localmente — funciona sem internet',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.textLight,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BUILDERS DE SEÇÃO
  // ---------------------------------------------------------------------------

  Widget _buildEstagioFenologicoGrid() {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.2,
      children: EstagioFenologico.values.map((estagio) {
        final selecionado = _estagioSelecionado == estagio;
        return GestureDetector(
          onTap: () => setState(() => _estagioSelecionado = estagio),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: selecionado
                  ? AppTheme.primaryGreen.withOpacity(0.12)
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selecionado
                    ? AppTheme.primaryGreen
                    : AppTheme.dividerGrey,
                width: selecionado ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(estagio.emoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 4),
                Text(
                  estagio.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selecionado
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: selecionado
                        ? AppTheme.primaryGreen
                        : AppTheme.textDark,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNivelInfestacaoChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: NivelInfestacao.values.map((nivel) {
        final selecionado = _nivelSelecionado == nivel;
        final cor = Color(nivel.colorValue);
        return GestureDetector(
          onTap: () => setState(() => _nivelSelecionado = nivel),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selecionado ? cor : cor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selecionado ? cor : cor.withOpacity(0.4),
                width: selecionado ? 2 : 1,
              ),
            ),
            child: Text(
              nivel.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight:
                    selecionado ? FontWeight.bold : FontWeight.normal,
                color: selecionado ? Colors.white : cor,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPragasMultiSelect() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: PragasComuns.lista.map((praga) {
        final selecionada = _pragasSelecionadas.contains(praga);

        // Extrai nome curto (antes dos parênteses) para o chip
        final nomeShort = praga.split('(').first.trim();

        return FilterChip(
          label: Text(
            nomeShort,
            style: TextStyle(
              fontSize: 12,
              color: selecionada ? Colors.white : AppTheme.textDark,
            ),
          ),
          selected: selecionada,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _pragasSelecionadas.add(praga);
              } else {
                _pragasSelecionadas.remove(praga);
              }
            });
          },
          selectedColor: AppTheme.secondaryBrown,
          checkmarkColor: Colors.white,
          backgroundColor: Colors.white,
          side: BorderSide(
            color: selecionada
                ? AppTheme.secondaryBrown
                : AppTheme.dividerGrey,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        );
      }).toList(),
    );
  }
}

// ---------------------------------------------------------------------------
// WIDGETS AUXILIARES DO FORMULÁRIO
// ---------------------------------------------------------------------------

/// Cabeçalho de seção do formulário com numeração visual.
class _SectionHeader extends StatelessWidget {
  final String numero;
  final String titulo;
  final IconData icone;
  final String? badge;

  const _SectionHeader({
    required this.numero,
    required this.titulo,
    required this.icone,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              numero,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icone, color: AppTheme.primaryGreen, size: 18),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppTheme.secondaryBrown.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badge!,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: AppTheme.secondaryBrown,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Botão de evidência (GPS / Foto) com ícone grande e sublabel informativo.
class _EvidenciaButton extends StatelessWidget {
  final IconData icone;
  final String label;
  final String sublabel;
  final Color cor;
  final bool carregando;
  final VoidCallback onTap;

  const _EvidenciaButton({
    required this.icone,
    required this.label,
    required this.sublabel,
    required this.cor,
    required this.carregando,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: carregando ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: cor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cor.withOpacity(0.35)),
        ),
        child: Column(
          children: [
            carregando
                ? SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: cor,
                    ),
                  )
                : Icon(icone, color: cor, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: cor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              sublabel,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textLight,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
