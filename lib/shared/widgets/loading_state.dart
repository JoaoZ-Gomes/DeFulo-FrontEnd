import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Mostrado enquanto os dados carregam.
class LoadingState extends StatelessWidget {
  final String message;

  const LoadingState({super.key, this.message = 'Carregando...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppEspacos.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppEspacos.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textos.bodyMedium!
                  .copyWith(color: context.cores.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}
