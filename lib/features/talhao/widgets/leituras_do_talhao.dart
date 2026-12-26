import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:flutter/material.dart';

/// Umidade do solo e temperatura, com alerta quando o solo está seco.
class LeiturasDoTalhao extends StatelessWidget {
  /// Abaixo desta porcentagem, a umidade é destacada como crítica.
  static const _umidadeCritica = 25;

  final TalhaoLocal talhao;

  const LeiturasDoTalhao({super.key, required this.talhao});

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final umidade = talhao.umidadeSolo;
    final temperatura = talhao.temperatura;
    final critica = umidade != null && umidade < _umidadeCritica;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: InfoTile(
            label: critica ? 'Umidade do solo (crítica)' : 'Umidade do solo',
            value: umidade == null
                ? 'Sem leitura'
                : '${Formatos.numero(umidade)}%',
            icon: critica ? Icons.warning_outlined : Icons.water_drop_outlined,
            iconColor: critica ? cores.erro : null,
            valueColor: critica ? cores.erro : null,
          ),
        ),
        const SizedBox(width: AppEspacos.sm),
        Expanded(
          child: InfoTile(
            label: 'Temperatura',
            value: temperatura == null
                ? 'Sem leitura'
                : '${Formatos.numero(temperatura)} °C',
            icon: Icons.thermostat_outlined,
          ),
        ),
      ],
    );
  }
}
