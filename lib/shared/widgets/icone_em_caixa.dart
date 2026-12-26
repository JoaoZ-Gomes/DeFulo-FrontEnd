import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Ícone decorativo sobre um quadrado da mesma cor, clareada.
class IconeEmCaixa extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final double tamanho;

  const IconeEmCaixa({
    super.key,
    required this.icone,
    required this.cor,
    this.tamanho = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: cor.suave,
        borderRadius: BorderRadius.circular(AppRaios.md),
      ),
      child: Icon(icone, color: cor, size: tamanho / 2),
    );
  }
}
