import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/opcao_da_grade.dart';
import 'package:flutter/material.dart';

/// Escolha única entre opções com emoji e nome. A altura acompanha o texto,
/// por isso nada é cortado com letra grande.
class GradeDeOpcoes<T> extends StatelessWidget {
  final List<T> opcoes;
  final T? selecionada;
  final String Function(T opcao) emoji;
  final String Function(T opcao) label;
  final ValueChanged<T> aoEscolher;

  const GradeDeOpcoes({
    super.key,
    required this.opcoes,
    required this.selecionada,
    required this.emoji,
    required this.label,
    required this.aoEscolher,
  });

  @override
  Widget build(BuildContext context) {
    final larguraMinima = MediaQuery.textScalerOf(context).scale(100);

    return LayoutBuilder(
      builder: (context, limites) {
        const espaco = AppEspacos.xs;
        final colunas =
            ((limites.maxWidth + espaco) ~/ (larguraMinima + espaco))
                .clamp(1, 6);
        return Column(
          children: [
            for (var i = 0; i < opcoes.length; i += colunas)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : espaco),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var c = i; c < i + colunas; c++) ...[
                        if (c > i) const SizedBox(width: espaco),
                        Expanded(
                          child: c < opcoes.length
                              ? OpcaoDaGrade(
                                  emoji: emoji(opcoes[c]),
                                  label: label(opcoes[c]),
                                  marcada: opcoes[c] == selecionada,
                                  aoTocar: () => aoEscolher(opcoes[c]),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
