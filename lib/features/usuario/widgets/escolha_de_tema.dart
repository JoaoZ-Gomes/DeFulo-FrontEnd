import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/core/theme/tema_provider.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Escolha entre tema claro, escuro ou o mesmo do aparelho.
class EscolhaDeTema extends ConsumerWidget {
  const EscolhaDeTema({super.key});

  static const _opcoes = [
    (ThemeMode.system, 'Automático', 'Igual ao do aparelho'),
    (ThemeMode.light, 'Claro', null),
    (ThemeMode.dark, 'Escuro', null),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DeFuloCard(
      padding: const EdgeInsets.symmetric(vertical: AppEspacos.xs),
      child: RadioGroup<ThemeMode>(
        groupValue: ref.watch(temaProvider),
        onChanged: (tema) => ref.read(temaProvider.notifier).escolher(tema!),
        child: Column(
          children: [
            for (final (tema, nome, detalhe) in _opcoes)
              RadioListTile(
                value: tema,
                title: Text(nome),
                subtitle: detalhe == null ? null : Text(detalhe),
              ),
          ],
        ),
      ),
    );
  }
}
