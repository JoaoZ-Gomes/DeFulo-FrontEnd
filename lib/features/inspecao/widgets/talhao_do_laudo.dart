import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:flutter/material.dart';

/// Talhão inspecionado, com a opção de escolher ou trocar.
class TalhaoDoLaudo extends StatelessWidget {
  final String? nome;
  final VoidCallback? aoEscolher;

  const TalhaoDoLaudo({super.key, required this.nome, this.aoEscolher});

  @override
  Widget build(BuildContext context) {
    return DeFuloCard(
      padding: const EdgeInsets.symmetric(
          horizontal: AppEspacos.sm, vertical: AppEspacos.xs),
      child: Row(
        children: [
          Expanded(
            child: InfoTile(
              icon: Icons.map_outlined,
              label: 'Talhão selecionado',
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
