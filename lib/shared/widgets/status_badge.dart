import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Selo curto de situação. O fundo é a própria [cor], clareada.
class StatusBadge extends StatelessWidget {
  final String label;
  final Color cor;
  final IconData? icone;

  const StatusBadge({
    super.key,
    required this.label,
    required this.cor,
    this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppEspacos.xs,
        vertical: AppEspacos.xxs,
      ),
      decoration: BoxDecoration(
        color: cor.suave,
        borderRadius: BorderRadius.circular(AppRaios.sm),
      ),
      child: Text.rich(
        TextSpan(children: [
          if (icone != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: AppEspacos.xxs),
                child: Icon(icone, size: 14, color: cor),
              ),
            ),
          TextSpan(text: label),
        ]),
        style: context.textos.labelSmall!.copyWith(color: cor),
      ),
    );
  }
}
