import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/model/tipo_evento.dart';
import 'package:defulo/features/evento/widgets/evento_status_badge.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:flutter/material.dart';

/// Evento completo na lista, com as ações de executar e editar.
class EventoCard extends StatelessWidget {
  final EventoLocal evento;
  final VoidCallback aoExecutar;
  final VoidCallback aoAbrir;

  const EventoCard({
    super.key,
    required this.evento,
    required this.aoExecutar,
    required this.aoAbrir,
  });

  @override
  Widget build(BuildContext context) {
    final descricao = evento.descricao ?? '';
    final quantidade = evento.quantidade ?? '';

    return DeFuloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppEspacos.xs,
            runSpacing: AppEspacos.xxs,
            children: [
              Text(TipoEvento.labelDe(evento.tipo),
                  style: context.textos.titleMedium),
              EventoStatusBadge(status: evento.status),
            ],
          ),
          Text(Formatos.dataHora(evento.dataEvento),
              style: context.textos.bodySmall),
          if (descricao.isNotEmpty) ...[
            const SizedBox(height: AppEspacos.sm),
            Text(descricao),
          ],
          const SizedBox(height: AppEspacos.sm),
          InfoTile(
            icon: TipoEvento.iconeDe(evento.tipo),
            label: 'Responsável',
            value: evento.responsavel ?? 'Não informado',
          ),
          for (final produto
              in evento.aplicacao?.produtos ?? const <ProdutoAplicado>[]) ...[
            const SizedBox(height: AppEspacos.xs),
            InfoTile(
              icon: Icons.science_outlined,
              label: produto.nome,
              value: '${Formatos.numeroParaCampo(produto.dose)} '
                  '${produto.unidade} · carência de '
                  '${produto.carenciaDias} '
                  '${produto.carenciaDias == 1 ? 'dia' : 'dias'}',
            ),
          ],
          if (evento.aplicacao?.alvo case final alvo?) ...[
            const SizedBox(height: AppEspacos.xs),
            InfoTile(
              icon: Icons.bug_report_outlined,
              label: 'Alvo',
              value: alvo,
            ),
          ],
          if (quantidade.isNotEmpty) ...[
            const SizedBox(height: AppEspacos.xs),
            InfoTile(
              icon: Icons.straighten,
              label: 'Quantidade',
              value: quantidade,
            ),
          ],
          if (evento.custo case final custo?) ...[
            const SizedBox(height: AppEspacos.xs),
            InfoTile(
              icon: Icons.payments_outlined,
              label: 'Custo',
              value: Formatos.dinheiro(custo),
            ),
          ],
          const SizedBox(height: AppEspacos.sm),
          Row(
            children: [
              if (evento.status == 'PENDENTE') ...[
                Expanded(
                  child: FilledButton(
                    onPressed: aoExecutar,
                    child: const Text('Marcar executado',
                        textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: AppEspacos.xs),
              ],
              Expanded(
                child: OutlinedButton(
                  onPressed: aoAbrir,
                  child: const Text('Detalhes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
