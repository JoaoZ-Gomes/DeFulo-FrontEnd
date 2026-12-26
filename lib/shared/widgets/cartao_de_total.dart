import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/icone_em_caixa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Total de registros de um tipo. Mostra "…" enquanto carrega.
class CartaoDeTotal extends StatelessWidget {
  final String titulo;
  final AsyncValue<List<Object?>> itens;
  final IconData icone;
  final Color cor;

  const CartaoDeTotal({
    super.key,
    required this.titulo,
    required this.itens,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: DeFuloCard(
        padding: const EdgeInsets.all(AppEspacos.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconeEmCaixa(icone: icone, cor: cor),
            const SizedBox(height: AppEspacos.xs),
            Text(
              itens.when(
                data: (lista) => '${lista.length}',
                loading: () => '…',
                error: (_, __) => '–',
              ),
              style: context.textos.headlineSmall,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(titulo, style: context.textos.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}
