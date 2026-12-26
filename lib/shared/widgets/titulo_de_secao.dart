import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Título de uma parte da tela, com uma ação opcional à direita. Se não couber
/// (letra grande), a ação desce para a linha seguinte.
class TituloDeSecao extends StatelessWidget {
  final String titulo;
  final Widget? acao;

  const TituloDeSecao(this.titulo, {super.key, this.acao});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppEspacos.xs),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(titulo, style: context.textos.titleMedium),
            ),
            if (acao != null) acao!,
          ],
        ),
      ),
    );
  }
}
