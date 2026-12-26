import 'package:defulo/core/providers/sync_status_provider.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/sync/engine/sync_engine.dart';
import 'package:defulo/core/sync/sync_providers.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/icone_em_caixa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Situação da sincronização. Tocar sincroniza ou, se a sessão expirou, abre o
/// login.
class CartaoDeSincronizacao extends ConsumerWidget {
  const CartaoDeSincronizacao({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendentes = ref.watch(pendingSyncCountProvider).valueOrNull ?? 0;
    final expirou =
        ref.watch(authStateProvider).valueOrNull?.sessaoExpirada ?? false;
    final sincronizando =
        ref.watch(estadoDoSyncProvider).valueOrNull == SyncEngineState.syncing;
    final ultimaVez = ref.watch(lastSyncTimestampProvider);
    final emDia = pendentes == 0 && !expirou && ultimaVez.valueOrNull != null;
    final cor = emDia ? context.cores.sucesso : context.cores.aviso;

    final situacao = expirou
        ? 'Sua sessão expirou. Toque para entrar de novo.'
        : sincronizando
            ? 'Sincronizando...'
            : pendentes > 0
                ? '$pendentes ${pendentes == 1 ? 'alteração pendente' : 'alterações pendentes'}'
                : ultimaVez.when(
                    data: (quando) => quando == null
                        ? 'Ainda não sincronizado'
                        : 'Última vez em ${Formatos.dataHora(quando)}',
                    loading: () => 'Verificando...',
                    error: (_, __) => 'Não foi possível verificar',
                  );

    return DeFuloCard(
      onTap: sincronizando ? null : () => sincronizarAgora(context, ref),
      child: Row(
        children: [
          IconeEmCaixa(
            icone: emDia ? Icons.cloud_done : Icons.cloud_upload_outlined,
            cor: cor,
            tamanho: 48,
          ),
          const SizedBox(width: AppEspacos.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sincronização', style: context.textos.titleSmall),
                Text(situacao, style: context.textos.bodySmall),
              ],
            ),
          ),
          Icon(emDia ? Icons.check_circle : Icons.schedule, color: cor),
        ],
      ),
    );
  }
}
