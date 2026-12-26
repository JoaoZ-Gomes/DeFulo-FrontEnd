import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/offline/screens/offline_screen.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:flutter/material.dart';

/// Faixa acima da tela enquanto não há conexão. Não bloqueia o uso do app.
class FaixaOffline extends StatelessWidget {
  const FaixaOffline({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppMarca.campo,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(left: AppEspacos.md),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: AppMarca.ambar, size: 20),
              const SizedBox(width: AppEspacos.xs),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    'Sem conexão. Seus dados ficam salvos no aparelho.',
                    style: context.textos.bodySmall!
                        .copyWith(color: AppMarca.sobreMarca),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.abrir(const OfflineScreen()),
                style: TextButton.styleFrom(foregroundColor: AppMarca.ambar),
                child: const Text('Ver status'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
