import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/features/inspecao/providers/inspecao_providers.dart';
import 'package:defulo/features/inspecao/screens/inspecao_form_screen.dart';
import 'package:defulo/features/inspecao/screens/laudo_screen.dart';
import 'package:defulo/features/inspecao/widgets/laudo_card.dart';
import 'package:defulo/features/inspecao/widgets/legenda_de_envio.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/lista_de_cards.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Caderno de Campo: laudos de inspeção guardados no aparelho.
class LaudosListScreen extends ConsumerWidget {
  const LaudosListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final podeFazerLaudo =
        ref.watch(authStateProvider).valueOrNull?.podeFazerLaudo ?? false;
    void novaInspecao() => context.abrir(const InspecaoFormScreen());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Caderno de Campo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Legenda dos ícones de envio',
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const LegendaDeEnvio(),
            ),
          ),
        ],
      ),
      body: ref.watch(todasInspecoesProvider).when(
            loading: () =>
                const LoadingState(message: 'Carregando caderno de campo...'),
            error: (_, __) => ErrorState(
              message: 'Não foi possível carregar os laudos.',
              onRetry: () => ref.invalidate(todasInspecoesProvider),
            ),
            data: (laudos) => laudos.isEmpty
                ? EmptyState(
                    icon: Icons.biotech,
                    title: 'Nenhum laudo registrado',
                    message: podeFazerLaudo
                        ? 'Faça a primeira inspeção. Funciona sem internet.'
                        : 'Os laudos do engenheiro agrônomo aparecem aqui.',
                    actionLabel: 'Nova Inspeção',
                    onAction: podeFazerLaudo ? novaInspecao : null,
                  )
                : ListaDeCards(
                    itens: laudos,
                    aoAtualizar: () => sincronizarAgora(context, ref),
                    construir: (laudo) => LaudoCard(
                      laudo: laudo,
                      aoAbrir: () =>
                          context.abrir(LaudoScreen(laudoId: laudo.id)),
                    ),
                  ),
          ),
      floatingActionButton: podeFazerLaudo
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: novaInspecao,
              icon: const Icon(Icons.add_chart),
              label: const Text('Nova Inspeção'),
            )
          : null,
    );
  }
}
