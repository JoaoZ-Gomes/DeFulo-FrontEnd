import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/inspecao/widgets/status_do_laudo.dart';
import 'package:flutter/material.dart';

/// Explica os ícones de envio dos laudos.
class LegendaDeEnvio extends StatelessWidget {
  const LegendaDeEnvio({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Envio dos laudos'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final status in StatusDoLaudo.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(status.icone, color: status.cor(context)),
              title: Text(status.label, style: context.textos.titleSmall),
              subtitle: Text(status.explicacao),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Entendi'),
        ),
      ],
    );
  }
}
