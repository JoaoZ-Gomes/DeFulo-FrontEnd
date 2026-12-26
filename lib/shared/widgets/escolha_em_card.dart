import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:flutter/material.dart';

/// Registro escolhido em uma lista, com a opção de escolher ou trocar.
class EscolhaEmCard extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final String? nome;
  final VoidCallback? aoEscolher;

  const EscolhaEmCard({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.nome,
    this.aoEscolher,
  });

  @override
  Widget build(BuildContext context) {
    return DeFuloCard(
      padding: const EdgeInsets.symmetric(
          horizontal: AppEspacos.sm, vertical: AppEspacos.xs),
      child: Row(
        children: [
          Expanded(
            child: InfoTile(
              icon: icone,
              label: rotulo,
              value: nome ?? 'Nenhum',
            ),
          ),
          TextButton(
            onPressed: aoEscolher,
            child: Text(nome == null ? 'Escolher' : 'Trocar'),
          ),
        ],
      ),
    );
  }
}
