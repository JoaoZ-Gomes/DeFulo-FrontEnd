import 'package:defulo/core/services/localizacao.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:flutter/material.dart';

/// Situação da leitura do GPS no formulário, com a opção de ler de novo.
class LocalDaInspecao extends StatelessWidget {
  final Ponto? ponto;

  /// Motivo de não haver ponto; null enquanto o GPS procura.
  final String? falha;
  final bool lendo;
  final VoidCallback aoLer;

  const LocalDaInspecao({
    super.key,
    required this.ponto,
    required this.falha,
    required this.lendo,
    required this.aoLer,
  });

  @override
  Widget build(BuildContext context) {
    final lido = ponto;
    return Row(
      children: [
        Expanded(
          child: InfoTile(
            icon:
                lido == null ? Icons.location_off_outlined : Icons.my_location,
            label: 'Localização pelo GPS',
            value: lendo
                ? 'Procurando sinal...'
                : lido == null
                    ? falha ?? 'Não capturada'
                    : 'Capturada, com margem de ${lido.precisao.round()} m',
          ),
        ),
        TextButton(
          onPressed: lendo ? null : aoLer,
          child: Text(lido == null ? 'Tentar' : 'Atualizar'),
        ),
      ],
    );
  }
}
