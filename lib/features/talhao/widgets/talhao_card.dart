import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/widgets/dados_do_talhao.dart';
import 'package:defulo/features/talhao/widgets/talhao_status_badge.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:flutter/material.dart';

/// Talhão na lista.
class TalhaoCard extends StatelessWidget {
  final TalhaoLocal talhao;
  final VoidCallback aoAbrir;
  final VoidCallback aoRegistrarEvento;

  const TalhaoCard({
    super.key,
    required this.talhao,
    required this.aoAbrir,
    required this.aoRegistrarEvento,
  });

  @override
  Widget build(BuildContext context) {
    return DeFuloCard(
      onTap: aoAbrir,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppEspacos.xs,
            runSpacing: AppEspacos.xxs,
            children: [
              Text(talhao.nome, style: context.textos.titleMedium),
              TalhaoStatusBadge(status: talhao.status),
            ],
          ),
          const SizedBox(height: AppEspacos.sm),
          DadosDoTalhao(talhao: talhao),
          const SizedBox(height: AppEspacos.md),
          FilledButton(
            onPressed: aoRegistrarEvento,
            child: const Text('Registrar Evento'),
          ),
        ],
      ),
    );
  }
}
