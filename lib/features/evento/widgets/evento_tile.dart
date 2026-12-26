import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/model/tipo_evento.dart';
import 'package:defulo/features/evento/widgets/evento_status_badge.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/icone_em_caixa.dart';
import 'package:flutter/material.dart';

/// Resumo de um evento em uma linha, com exclusão opcional.
class EventoTile extends StatelessWidget {
  final EventoLocal evento;
  final VoidCallback? aoExcluir;

  const EventoTile({super.key, required this.evento, this.aoExcluir});

  @override
  Widget build(BuildContext context) {
    final tipo = TipoEvento.labelDe(evento.tipo);
    return DeFuloCard(
      padding: const EdgeInsets.all(AppEspacos.sm),
      child: Row(
        children: [
          IconeEmCaixa(
            icone: TipoEvento.iconeDe(evento.tipo),
            cor: context.cores.primaria,
          ),
          const SizedBox(width: AppEspacos.sm),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppEspacos.xs,
              runSpacing: AppEspacos.xxs,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tipo, style: context.textos.titleSmall),
                    Text(Formatos.data(evento.dataEvento),
                        style: context.textos.bodySmall),
                    if (evento.custo case final custo?)
                      Text(Formatos.dinheiro(custo),
                          style: context.textos.bodySmall),
                  ],
                ),
                EventoStatusBadge(status: evento.status),
              ],
            ),
          ),
          if (aoExcluir != null)
            IconButton(
              tooltip: 'Excluir evento de $tipo',
              icon: const Icon(Icons.delete_outline),
              color: context.cores.textoSuave,
              onPressed: aoExcluir,
            ),
        ],
      ),
    );
  }
}
