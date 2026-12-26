import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:defulo/features/inspecao/model/laudo.dart';
import 'package:defulo/features/inspecao/widgets/cor_do_nivel.dart';
import 'package:defulo/features/inspecao/widgets/status_do_laudo.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Laudo na lista.
class LaudoCard extends StatelessWidget {
  final InspecoesCampoLocalData laudo;

  final VoidCallback aoAbrir;

  const LaudoCard({super.key, required this.laudo, required this.aoAbrir});

  @override
  Widget build(BuildContext context) {
    final nivel = laudo.nivel;
    final estagio = laudo.estagio;
    final status = StatusDoLaudo.deCodigo(laudo.statusSync);
    final pragas = laudo.pragasDetectadas.map(PragasComuns.nomePopular);
    final observacoes = laudo.observacoesTecnicas ?? '';
    final recomendacao = laudo.recomendacaoManejo ?? '';

    return DeFuloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Formatos.dataHora(laudo.data),
                  style: context.textos.bodySmall,
                ),
              ),
              Tooltip(
                message: status.label,
                child: Icon(status.icone, color: status.cor(context), size: 20),
              ),
            ],
          ),
          const SizedBox(height: AppEspacos.xs),
          Wrap(
            spacing: AppEspacos.xs,
            runSpacing: AppEspacos.xxs,
            children: [
              StatusBadge(
                label: estagio.label,
                cor: context.cores.primaria,
                icone: Icons.spa,
              ),
              StatusBadge(
                label: 'Infestação: ${nivel.label}',
                cor: nivel.cor(context),
              ),
            ],
          ),
          const SizedBox(height: AppEspacos.sm),
          Text(
            pragas.isEmpty ? 'Nenhuma praga registrada' : pragas.join(', '),
            style: context.textos.titleSmall,
          ),
          if (observacoes.isNotEmpty) ...[
            const SizedBox(height: AppEspacos.xs),
            Text('Observações: $observacoes'),
          ],
          if (recomendacao.isNotEmpty) ...[
            const SizedBox(height: AppEspacos.xs),
            Text('Prescrição: $recomendacao'),
          ],
          if (laudo.pedeControle) ...[
            const SizedBox(height: AppEspacos.sm),
            AvisoEmCaixa(
              texto: 'Nível de ação atingido: intervenção recomendada',
              icone: Icons.warning_amber,
              cor: context.cores.erro,
            ),
          ],
          const SizedBox(height: AppEspacos.sm),
          OutlinedButton.icon(
            onPressed: aoAbrir,
            icon: Icon(laudo.temFoto
                ? Icons.photo_outlined
                : Icons.description_outlined),
            label: Text(laudo.temFoto ? 'Ver laudo e foto' : 'Ver laudo'),
          ),
        ],
      ),
    );
  }
}
