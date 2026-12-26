import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/features/talhao/widgets/leituras_do_talhao.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:flutter/material.dart';

/// Área, cultura e leituras do talhão, na lista e no detalhe.
class DadosDoTalhao extends StatelessWidget {
  final TalhaoLocal talhao;

  const DadosDoTalhao({super.key, required this.talhao});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: InfoTile(
                label: 'Área',
                value: Formatos.hectares(talhao.area),
                icon: Icons.square_foot,
              ),
            ),
            const SizedBox(width: AppEspacos.sm),
            Expanded(
              child: InfoTile(
                label: 'Cultura',
                value: talhao.culturaAtual ?? 'Não informada',
                icon: Icons.grass,
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppEspacos.sm),
          child: Divider(),
        ),
        LeiturasDoTalhao(talhao: talhao),
      ],
    );
  }
}
