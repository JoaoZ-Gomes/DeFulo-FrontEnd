import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/fazenda/screens/nova_fazenda_screen.dart';
import 'package:defulo/features/fazenda/widgets/talhoes_da_fazenda.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dados de uma fazenda e os talhões dela.
class FazendaDetailScreen extends ConsumerWidget {
  final int fazendaId;

  const FazendaDetailScreen({super.key, required this.fazendaId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fazendaAsync = ref.watch(fazendaPorIdProvider(fazendaId));
    final fazenda = fazendaAsync.valueOrNull;
    final podeAlterar =
        ref.watch(authStateProvider).valueOrNull?.podeAlterarFazendas ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(fazenda?.nome ?? 'Fazenda'),
        actions: [
          if (fazenda != null && podeAlterar)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Editar fazenda',
              onPressed: () =>
                  context.abrir(NovaFazendaScreen(fazendaExistente: fazenda)),
            ),
        ],
      ),
      body: fazendaAsync.when(
        loading: () => const LoadingState(),
        error: (_, __) => ErrorState(
          message: 'Não foi possível carregar a fazenda.',
          onRetry: () => ref.invalidate(fazendaPorIdProvider(fazendaId)),
        ),
        data: (FazendaLocal? fazenda) => fazenda == null
            ? const ErrorState(message: 'Fazenda não encontrada.')
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppEspacos.md),
                child: ConteudoLimitado(
                  largura: AppLarguras.formulario,
                  child: Column(
                    children: [
                      DeFuloCard(
                        child: Column(
                          children: [
                            InfoTile(
                              icon: Icons.person_outline,
                              label: 'Produtor',
                              value: fazenda.produtorNome ?? 'Não informado',
                            ),
                            const SizedBox(height: AppEspacos.sm),
                            InfoTile(
                              icon: Icons.straighten,
                              label: 'Área total',
                              value: Formatos.hectares(fazenda.areaTotal),
                            ),
                            const SizedBox(height: AppEspacos.sm),
                            InfoTile(
                              icon: Icons.location_on_outlined,
                              label: 'Localização',
                              value: fazenda.localizacao ?? 'Não informada',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppEspacos.lg),
                      TalhoesDaFazenda(
                          fazenda: fazenda, podeCadastrar: podeAlterar),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
