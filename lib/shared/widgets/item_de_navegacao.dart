import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/icone_em_caixa.dart';
import 'package:flutter/material.dart';

/// Card de uma linha que abre outra tela: ícone, título, detalhe e seta.
class ItemDeNavegacao extends StatelessWidget {
  final IconData icone;
  final Color? cor;
  final String titulo;
  final String detalhe;
  final VoidCallback aoTocar;

  const ItemDeNavegacao({
    super.key,
    required this.icone,
    this.cor,
    required this.titulo,
    required this.detalhe,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return DeFuloCard(
      padding: const EdgeInsets.all(AppEspacos.sm),
      onTap: aoTocar,
      child: Row(
        children: [
          IconeEmCaixa(icone: icone, cor: cor ?? context.cores.primaria),
          const SizedBox(width: AppEspacos.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: context.textos.titleSmall),
                Text(detalhe, style: context.textos.bodySmall),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: context.cores.textoSuave),
        ],
      ),
    );
  }
}
