import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Data em que a colheita do talhão é liberada. Some se já estiver liberada.
class AvisoDeCarencia extends ConsumerWidget {
  final int talhaoId;

  const AvisoDeCarencia({super.key, required this.talhaoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carencia = Carencia.em(DateTime.now(),
        ref.watch(eventosPorTalhaoProvider(talhaoId)).valueOrNull ?? const []);
    if (carencia == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppEspacos.md),
      child: AvisoEmCaixa(
        texto: 'Em carência: não colher antes de '
            '${Formatos.data(carencia.liberadaEm)} (${carencia.produto}).',
        icone: Icons.warning_amber_rounded,
        cor: context.cores.aviso,
      ),
    );
  }
}
