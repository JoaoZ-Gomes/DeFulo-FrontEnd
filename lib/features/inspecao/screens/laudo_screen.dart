import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/compartilhar.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/inspecao/model/fotos_do_laudo.dart';
import 'package:defulo/features/inspecao/model/laudo.dart';
import 'package:defulo/features/inspecao/model/pdf_do_laudo.dart';
import 'package:defulo/features/inspecao/providers/inspecao_providers.dart';
import 'package:defulo/features/inspecao/widgets/campos_da_amostragem.dart';
import 'package:defulo/features/safra/providers/safra_providers.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:defulo/shared/widgets/botao_de_salvar.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Laudo completo, com a foto e o PDF para entregar ao produtor.
class LaudoScreen extends ConsumerStatefulWidget {
  final int laudoId;

  const LaudoScreen({super.key, required this.laudoId});

  @override
  ConsumerState<LaudoScreen> createState() => _LaudoScreenState();
}

class _LaudoScreenState extends ConsumerState<LaudoScreen> {
  bool _gerando = false;

  /// O que falta para o PDF, ou null se ele pode ser gerado.
  String? _impedimento(final InspecoesCampoLocalData laudo) {
    if (laudo.idRemote == null || laudo.responsavelNome == null) {
      return 'O PDF fica disponível depois que o laudo for sincronizado.';
    }
    if ((laudo.responsavelCrea ?? '').isEmpty) {
      final usuario = ref.read(authStateProvider).valueOrNull;
      return usuario?.podeFazerLaudo ?? false
          ? 'Para gerar o PDF, o responsável precisa informar o CREA em '
              'Perfil, Editar.'
          : 'O engenheiro responsável ainda não informou o CREA.';
    }
    return null;
  }

  Future<void> _gerarPdf(final InspecoesCampoLocalData laudo) async {
    setState(() => _gerando = true);
    String? aviso;
    try {
      Uint8List? foto;
      if (laudo.temFoto) {
        try {
          foto = await ref.read(_foto(laudo).future);
        } catch (e) {
          Logger().w('Foto do laudo não baixada', error: e);
        }
        if (foto == null) {
          aviso = 'A foto não está neste aparelho. Conecte-se à internet para '
              'gerar o PDF.';
          return;
        }
      }
      final talhao = await ref.read(talhaoPorIdProvider(laudo.talhaoId).future);
      final fazenda =
          await ref.read(fazendaPorIdProvider(laudo.fazendaId).future);
      final safra = laudo.safraId == null
          ? null
          : await ref.read(safraPorIdProvider(laudo.safraId!).future);
      final pdf = await pdfDoLaudo(
        laudo: laudo,
        talhao: talhao,
        fazenda: fazenda,
        safra: safra,
        foto: foto,
        arquivos: rootBundle,
      );
      await ref
          .read(compartilharProvider)
          .pdf('laudo-${laudo.idRemote}.pdf', pdf);
    } catch (e) {
      Logger().e('Falha ao gerar o PDF do laudo', error: e);
      aviso = 'Não foi possível gerar o PDF. Tente de novo.';
    } finally {
      if (mounted) {
        setState(() => _gerando = false);
        if (aviso != null) mostrarAviso(context, aviso);
      }
    }
  }

  static AutoDisposeFutureProvider<Uint8List?> _foto(
          final InspecoesCampoLocalData laudo) =>
      fotoDoLaudoProvider((local: laudo.fotoPathLocal, remota: laudo.fotoUrl));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laudo')),
      body: ref.watch(todasInspecoesProvider).when(
            loading: () => const LoadingState(),
            error: (_, __) => ErrorState(
              message: 'Não foi possível carregar o laudo.',
              onRetry: () => ref.invalidate(todasInspecoesProvider),
            ),
            data: (laudos) {
              final laudo =
                  laudos.where((l) => l.id == widget.laudoId).firstOrNull;
              return laudo == null
                  ? const ErrorState(message: 'Laudo não encontrado.')
                  : _conteudo(laudo);
            },
          ),
    );
  }

  Widget _conteudo(final InspecoesCampoLocalData laudo) {
    final talhao = ref.watch(talhaoPorIdProvider(laudo.talhaoId)).valueOrNull;
    final fazenda =
        ref.watch(fazendaPorIdProvider(laudo.fazendaId)).valueOrNull;
    final safra = laudo.safraId == null
        ? null
        : ref.watch(safraPorIdProvider(laudo.safraId!)).valueOrNull;
    final pragas = laudo.pragasDetectadas;
    final impedimento = _impedimento(laudo);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppEspacos.md),
      child: ConteudoLimitado(
        largura: AppLarguras.formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DeFuloCard(
              child: Column(
                children: [
                  for (final (rotulo, valor, icone) in [
                    ('Data', Formatos.dataHora(laudo.data), Icons.event),
                    ('Fazenda', fazenda?.nome, Icons.home_work_outlined),
                    ('Talhão', talhao?.nome, Icons.grid_on),
                    (
                      'Cultura',
                      safra?.culturaComCultivar ?? talhao?.culturaAtual,
                      Icons.grass
                    ),
                    ('Coordenadas', laudo.coordenadas, Icons.my_location),
                    ('Estágio fenológico', laudo.estagio.label, Icons.spa),
                    ('Infestação', laudo.nivel.label, Icons.warning_amber),
                    (
                      'Pragas e doenças',
                      pragas.isEmpty ? 'Nenhuma detectada' : pragas.join('\n'),
                      Icons.bug_report_outlined
                    ),
                    ('Responsável', laudo.responsavelNome, Icons.person),
                    ('CREA', laudo.responsavelCrea, Icons.verified_outlined),
                  ])
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppEspacos.xs),
                      child: InfoTile(
                        label: rotulo,
                        value: valor ?? 'Não informado',
                        icon: icone,
                      ),
                    ),
                ],
              ),
            ),
            if (laudo.contagens.isNotEmpty) ...[
              const SizedBox(height: AppEspacos.lg),
              const TituloDeSecao('Amostragem'),
              for (final contagem in laudo.contagens) ...[
                Text(contagem.praga, style: context.textos.titleSmall),
                Text('Por ponto: '
                    '${contagem.contagens.map(Formatos.numero).join(' | ')}'),
                const SizedBox(height: AppEspacos.xs),
                ResultadoDaAmostragem(contagem),
                const SizedBox(height: AppEspacos.sm),
              ],
            ],
            for (final (titulo, texto) in [
              ('Observações técnicas', laudo.observacoesTecnicas),
              ('Recomendação de manejo', laudo.recomendacaoManejo),
            ])
              if ((texto ?? '').isNotEmpty) ...[
                const SizedBox(height: AppEspacos.lg),
                TituloDeSecao(titulo),
                Text(texto!),
              ],
            if (laudo.temFoto) ...[
              const SizedBox(height: AppEspacos.lg),
              const TituloDeSecao('Foto'),
              ref.watch(_foto(laudo)).when(
                    loading: () => const LoadingState(),
                    error: (_, __) =>
                        const Text('Conecte-se à internet para ver a foto.'),
                    data: (foto) => foto == null
                        ? const Text('A foto não está mais neste aparelho.')
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(AppRaios.sm),
                            child: Image.memory(foto,
                                semanticLabel: 'Foto da inspeção'),
                          ),
                  ),
            ],
            const SizedBox(height: AppEspacos.lg),
            if (impedimento == null)
              BotaoDeSalvar(
                rotulo: 'Compartilhar PDF',
                salvando: _gerando,
                aoSalvar: () => _gerarPdf(laudo),
              )
            else
              AvisoEmCaixa(
                texto: impedimento,
                icone: Icons.picture_as_pdf_outlined,
                cor: context.cores.aviso,
              ),
          ],
        ),
      ),
    );
  }
}
