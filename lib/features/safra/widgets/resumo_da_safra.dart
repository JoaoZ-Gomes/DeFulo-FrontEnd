import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:defulo/shared/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dados, colheita e custo da [safra].
class ResumoDaSafra extends ConsumerWidget {
  final SafraLocal safra;

  const ResumoDaSafra({super.key, required this.safra});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventos =
        ref.watch(eventosPorTalhaoProvider(safra.talhaoId)).valueOrNull ??
            const <EventoLocal>[];
    final custo =
        SafraLocal.custoDe(eventos.where((e) => e.safraId == safra.id));
    final produtividade = safra.produtividade;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppEspacos.xs,
          runSpacing: AppEspacos.xxs,
          children: [
            Text(safra.culturaComCultivar, style: context.textos.titleMedium),
            safra.aberta
                ? StatusBadge(label: 'Aberta', cor: context.cores.sucesso)
                : StatusBadge(
                    label: 'Encerrada', cor: context.cores.textoSuave),
          ],
        ),
        for (final (rotulo, valor, icone) in [
          ('Plantio', Formatos.data(safra.dataPlantio), Icons.eco_outlined),
          ('Área plantada', Formatos.hectares(safra.areaHa), Icons.square_foot),
          if (safra.encerradaEm case final fim?)
            ('Fim da colheita', Formatos.data(fim), Icons.event_available),
          if (produtividade != null) ...[
            (
              'Total colhido',
              '${Formatos.numero(safra.producaoKg! / SafraLocal.kgPorSaca)} '
                  'sacas de 60 kg',
              Icons.agriculture
            ),
            (
              'Produtividade',
              '${Formatos.numero(produtividade)} sacas por hectare',
              Icons.trending_up
            ),
          ],
          (
            'Custo dos eventos executados',
            '${Formatos.dinheiro(custo)} '
                '(${Formatos.dinheiro(custo / safra.areaHa)} por hectare)',
            Icons.payments_outlined
          ),
        ]) ...[
          const SizedBox(height: AppEspacos.sm),
          InfoTile(label: rotulo, value: valor, icon: icone),
        ],
      ],
    );
  }
}
