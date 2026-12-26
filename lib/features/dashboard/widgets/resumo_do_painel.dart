import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/widgets/cartao_de_total.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Totais de fazendas, talhões e eventos.
class ResumoDoPainel extends ConsumerWidget {
  const ResumoDoPainel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: CartaoDeTotal(
            titulo: 'Fazendas',
            itens: ref.watch(todasFazendasProvider),
            icone: Icons.location_city,
            cor: context.cores.primaria,
          ),
        ),
        const SizedBox(width: AppEspacos.xs),
        Expanded(
          child: CartaoDeTotal(
            titulo: 'Talhões',
            itens: ref.watch(todosTalhoesProvider),
            icone: Icons.agriculture,
            cor: context.cores.aviso,
          ),
        ),
        const SizedBox(width: AppEspacos.xs),
        Expanded(
          child: CartaoDeTotal(
            titulo: 'Eventos',
            itens: ref.watch(todosEventosProvider),
            icone: Icons.event,
            cor: context.cores.sucesso,
          ),
        ),
      ],
    );
  }
}
