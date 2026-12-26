import 'package:flutter/material.dart';

/// Botão principal de formulário, com indicador enquanto salva.
class BotaoDeSalvar extends StatelessWidget {
  final String rotulo;
  final bool salvando;
  final VoidCallback aoSalvar;

  const BotaoDeSalvar({
    super.key,
    required this.rotulo,
    required this.salvando,
    required this.aoSalvar,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: salvando ? null : aoSalvar,
      child: salvando
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: 'Aguarde',
              ),
            )
          : Text(rotulo, textAlign: TextAlign.center),
    );
  }
}
