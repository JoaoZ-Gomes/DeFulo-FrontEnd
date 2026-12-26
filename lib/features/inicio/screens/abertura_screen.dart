import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Mostrada enquanto o app lê a sessão guardada.
class AberturaScreen extends StatelessWidget {
  const AberturaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRaios.lg),
              child: Image.asset(
                'assets/images/logo.png',
                width: 120,
                height: 120,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: AppEspacos.lg),
            Text(
              'DeFulo',
              style: context.textos.headlineMedium!
                  .copyWith(color: context.cores.primaria),
            ),
            const SizedBox(height: AppEspacos.xs),
            Text('Gestão de Inteligência Rural',
                style: context.textos.bodyMedium),
            const SizedBox(height: AppEspacos.xl),
            const CircularProgressIndicator(semanticsLabel: 'Abrindo o app'),
          ],
        ),
      ),
    );
  }
}
