import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/safra/providers/safra_providers.dart';
import 'package:defulo/features/safra/screens/nova_safra_screen.dart';
import 'package:defulo/features/safra/screens/safra_screen.dart';
import 'package:defulo/features/safra/widgets/resumo_da_safra.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Safra aberta do [talhao] e as anteriores.
class SafraDoTalhao extends ConsumerWidget {
  final TalhaoLocal talhao;

  const SafraDoTalhao({super.key, required this.talhao});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = safrasPorTalhaoProvider(talhao.id!);
    void abrirSafra() => context.abrir(NovaSafraScreen(talhao: talhao));

    return ref.watch(provider).when(
          loading: () => const LoadingState(),
          error: (_, __) => ErrorState(
            message: 'Não foi possível carregar as safras.',
            onRetry: () => ref.invalidate(provider),
          ),
          data: (safras) {
            final abertas = safras.where((s) => s.aberta);
            final encerradas = safras.where((s) => !s.aberta).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TituloDeSecao(
                  'Safra',
                  acao: abertas.isEmpty && encerradas.isNotEmpty
                      ? TextButton.icon(
                          onPressed: abrirSafra,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Abrir safra'),
                        )
                      : null,
                ),
                if (safras.isEmpty)
                  EmptyState(
                    icon: Icons.agriculture,
                    title: 'Nenhuma safra aberta',
                    message: 'Abra a safra para acompanhar custo e '
                        'produtividade.',
                    actionLabel: 'Abrir Safra',
                    onAction: abrirSafra,
                  ),
                for (final safra in abertas) ...[
                  DeFuloCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ResumoDaSafra(safra: safra),
                        const SizedBox(height: AppEspacos.sm),
                        OutlinedButton(
                          onPressed: () =>
                              context.abrir(SafraScreen(safraId: safra.id!)),
                          child: const Text('Ver ou encerrar safra'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppEspacos.xs),
                ],
                for (final safra in encerradas)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.history),
                    title: Text(safra.nome),
                    subtitle: Text(
                        '${Formatos.numero(safra.produtividade ?? 0)} sacas '
                        'por hectare'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.abrir(SafraScreen(safraId: safra.id!)),
                  ),
              ],
            );
          },
        );
  }
}
