import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Texto curto em destaque, com ícone, sobre a própria [cor] clareada.
class AvisoEmCaixa extends StatelessWidget {
  final String texto;
  final IconData icone;
  final Color cor;

  const AvisoEmCaixa({
    super.key,
    required this.texto,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppEspacos.sm),
        decoration: BoxDecoration(
          color: cor.suave,
          borderRadius: BorderRadius.circular(AppRaios.sm),
          border: Border.all(color: cor.contorno),
        ),
        child: Row(
          children: [
            Icon(icone, color: cor, size: 20),
            const SizedBox(width: AppEspacos.xs),
            Expanded(
              child: Text(
                texto,
                style: context.textos.titleSmall!.copyWith(color: cor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
