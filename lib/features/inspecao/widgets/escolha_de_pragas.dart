import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:flutter/material.dart';

/// Escolha de uma ou mais pragas e doenças comuns.
class EscolhaDePragas extends StatelessWidget {
  final Set<String> selecionadas;
  final void Function(String praga, {required bool marcada}) aoMudar;

  const EscolhaDePragas({
    super.key,
    required this.selecionadas,
    required this.aoMudar,
  });

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Wrap(
      spacing: AppEspacos.xs,
      children: [
        for (final praga in PragasComuns.lista)
          FilterChip(
            label: Text(PragasComuns.nomePopular(praga)),
            selected: selecionadas.contains(praga),
            onSelected: (marcada) => aoMudar(praga, marcada: marcada),
            selectedColor: cores.terra,
            checkmarkColor: cores.superficie,
            labelStyle: context.textos.titleSmall!.copyWith(
              color:
                  selecionadas.contains(praga) ? cores.superficie : cores.texto,
            ),
          ),
      ],
    );
  }
}
