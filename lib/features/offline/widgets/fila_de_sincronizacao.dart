import 'package:defulo/core/providers/sync_status_provider.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Quantas alterações faltam enviar e quais o servidor recusou.
class FilaDeSincronizacao extends ConsumerWidget {
  /// Quantas recusas são detalhadas; as demais viram "e mais N".
  static const _recusasVisiveis = 5;

  const FilaDeSincronizacao({super.key});

  static String _nomeDoTipo(final String tipo) => switch (tipo.toUpperCase()) {
        'FAZENDA' => 'Fazenda',
        'TALHAO' => 'Talhão',
        'SAFRA' => 'Safra',
        'EVENTO' => 'Evento',
        _ => 'Laudo',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cores = context.cores;
    final recusados = ref.watch(itensRecusadosProvider).valueOrNull ?? const [];
    final estiloDoErro = context.textos.bodyMedium!.copyWith(color: cores.erro);

    return DeFuloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ref.watch(pendingSyncCountProvider).when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => AvisoEmCaixa(
                  texto: 'Não foi possível ler a fila de envio.',
                  icone: Icons.error_outline,
                  cor: cores.erro,
                ),
                data: (total) => total == 0
                    ? AvisoEmCaixa(
                        texto: 'Tudo sincronizado',
                        icone: Icons.check_circle_rounded,
                        cor: cores.sucesso,
                      )
                    : AvisoEmCaixa(
                        texto: '$total '
                            '${total == 1 ? 'item aguarda' : 'itens aguardam'} '
                            'envio',
                        icone: Icons.cloud_upload_rounded,
                        cor: cores.aviso,
                      ),
              ),
          for (final item in recusados.take(_recusasVisiveis))
            Padding(
              padding: const EdgeInsets.only(top: AppEspacos.xs),
              child: Text(
                '${_nomeDoTipo(item.entityType)}: '
                '${item.errorMessage ?? 'recusado pelo servidor.'}',
                style: estiloDoErro,
              ),
            ),
          if (recusados.length > _recusasVisiveis)
            Padding(
              padding: const EdgeInsets.only(top: AppEspacos.xs),
              child: Text('e mais ${recusados.length - _recusasVisiveis}',
                  style: estiloDoErro),
            ),
          const SizedBox(height: AppEspacos.sm),
          Text(
            switch (ref.watch(lastSyncTimestampProvider)) {
              AsyncData(:final value?) =>
                'Última sincronização: ${Formatos.dataHora(value)}',
              AsyncData() => 'Nunca sincronizado',
              _ => '',
            },
            style: context.textos.bodySmall,
          ),
        ],
      ),
    );
  }
}
