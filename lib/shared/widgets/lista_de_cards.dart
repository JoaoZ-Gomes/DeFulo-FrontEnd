import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:flutter/material.dart';

/// Lista de cards que ganha colunas em telas largas e monta só o que aparece.
class ListaDeCards<T> extends StatelessWidget {
  final List<T> itens;
  final Widget Function(T item) construir;
  final RefreshCallback aoAtualizar;

  const ListaDeCards({
    super.key,
    required this.itens,
    required this.construir,
    required this.aoAtualizar,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: aoAtualizar,
      child: ConteudoLimitado(
        child: LayoutBuilder(
          builder: (context, limites) {
            final colunas =
                (limites.maxWidth ~/ AppLarguras.cardMinimo).clamp(1, 2);
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              // Embaixo sobra espaço para o botão flutuante.
              padding: const EdgeInsets.fromLTRB(
                  AppEspacos.md, AppEspacos.md, AppEspacos.md, 96),
              itemCount: (itens.length / colunas).ceil(),
              itemBuilder: (context, linha) => Padding(
                padding: const EdgeInsets.only(bottom: AppEspacos.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < colunas; i++) ...[
                      if (i > 0) const SizedBox(width: AppEspacos.sm),
                      Expanded(
                        child: linha * colunas + i < itens.length
                            ? construir(itens[linha * colunas + i])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
