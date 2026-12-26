import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Centraliza o conteúdo e impede que ele estique em telas largas.
class ConteudoLimitado extends StatelessWidget {
  final double largura;
  final Widget child;

  const ConteudoLimitado({
    super.key,
    this.largura = AppLarguras.conteudo,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: largura),
          child: child,
        ),
      );
}
