import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:defulo/features/inspecao/widgets/cor_do_nivel.dart';
import 'package:flutter/material.dart';

/// Escolha do nível de infestação, com a cor de cada um.
class EscolhaDeNivel extends StatelessWidget {
  final NivelInfestacao selecionado;
  final ValueChanged<NivelInfestacao> aoEscolher;

  const EscolhaDeNivel({
    super.key,
    required this.selecionado,
    required this.aoEscolher,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppEspacos.xs,
      runSpacing: AppEspacos.xxs,
      children: [
        for (final nivel in NivelInfestacao.values)
          ChoiceChip(
            label: Text(nivel.label),
            selected: nivel == selecionado,
            onSelected: (_) => aoEscolher(nivel),
            showCheckmark: false,
            selectedColor: nivel.cor(context),
            side: BorderSide(color: nivel.cor(context)),
            labelStyle: context.textos.titleSmall!.copyWith(
              color: nivel == selecionado
                  ? context.cores.superficie
                  : nivel.cor(context),
            ),
          ),
      ],
    );
  }
}
