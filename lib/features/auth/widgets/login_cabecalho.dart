import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Topo do login com a logo sobre as cores da marca.
class LoginCabecalho extends StatelessWidget {
  const LoginCabecalho({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppMarca.gradiente,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AppEspacos.xl),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppEspacos.xs),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRaios.lg + 8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRaios.lg),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 84,
                    height: 84,
                    semanticLabel: 'DeFulo',
                  ),
                ),
              ),
              const SizedBox(height: AppEspacos.md),
              Text(
                'Gestão de Inteligência Rural',
                textAlign: TextAlign.center,
                style: context.textos.bodyMedium!
                    .copyWith(color: AppMarca.sobreMarca),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
