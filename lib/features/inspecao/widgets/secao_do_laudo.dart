import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Parte numerada do formulário de laudo.
class SecaoDoLaudo extends StatelessWidget {
  final int numero;
  final String titulo;
  final String? explicacao;
  final Widget child;

  const SecaoDoLaudo({
    super.key,
    required this.numero,
    required this.titulo,
    this.explicacao,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                radius: 14,
                backgroundColor: cores.primaria,
                child: Text(
                  '$numero',
                  textScaler: TextScaler.noScaling,
                  style: context.textos.labelSmall!
                      .copyWith(color: cores.sobrePrimaria),
                ),
              ),
            ),
            const SizedBox(width: AppEspacos.xs),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(titulo, style: context.textos.titleMedium),
              ),
            ),
          ],
        ),
        if (explicacao != null)
          Padding(
            padding: const EdgeInsets.only(top: AppEspacos.xxs),
            child: Text(explicacao!, style: context.textos.bodySmall),
          ),
        const SizedBox(height: AppEspacos.sm),
        child,
      ],
    );
  }
}
