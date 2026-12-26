import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Card padrão do app. Com [onTap], vira um botão para toque, teclado e leitor
/// de tela.
class DeFuloCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const DeFuloCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppEspacos.md),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final conteudo = Padding(padding: padding, child: child);
    if (onTap == null) return Card(child: conteudo);
    return Semantics(
      button: true,
      child: Card(child: InkWell(onTap: onTap, child: conteudo)),
    );
  }
}
