import 'package:defulo/core/connectivity/connectivity_providers.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/inspecao/providers/inspecao_providers.dart';
import 'package:defulo/features/inspecao/screens/inspecao_form_screen.dart';
import 'package:defulo/features/inspecao/screens/laudos_list_screen.dart';
import 'package:defulo/features/offline/widgets/fila_de_sincronizacao.dart';
import 'package:defulo/features/offline/widgets/situacao_da_conexao.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/botao_de_salvar.dart';
import 'package:defulo/shared/widgets/cartao_de_total.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/item_de_navegacao.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Status do Campo: conexão, dados guardados no aparelho e fila de envio.
///
/// É só informativa: o app funciona sem internet, com o banco local.
class OfflineScreen extends ConsumerStatefulWidget {
  const OfflineScreen({super.key});

  @override
  ConsumerState<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends ConsumerState<OfflineScreen> {
  bool _sincronizando = false;

  Future<void> _sincronizar() async {
    setState(() => _sincronizando = true);
    try {
      await sincronizarAgora(context, ref);
    } finally {
      if (mounted) setState(() => _sincronizando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final podeFazerLaudo =
        ref.watch(authStateProvider).valueOrNull?.podeFazerLaudo ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Status do Campo')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SituacaoDaConexao(
              conectado:
                  ref.watch(connectivityStatusProvider).valueOrNull ?? false,
            ),
            Padding(
              padding: const EdgeInsets.all(AppEspacos.md),
              child: ConteudoLimitado(
                largura: AppLarguras.formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const TituloDeSecao('Dados no aparelho'),
                    Row(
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
                            titulo: 'Laudos',
                            itens: ref.watch(todasInspecoesProvider),
                            icone: Icons.biotech,
                            cor: context.cores.terra,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppEspacos.xs),
                    ItemDeNavegacao(
                      icone: Icons.menu_book_rounded,
                      titulo: 'Caderno de Campo',
                      detalhe: 'Laudos de inspeção fitossanitária',
                      aoTocar: () => context.abrir(const LaudosListScreen()),
                    ),
                    if (podeFazerLaudo) ...[
                      const SizedBox(height: AppEspacos.xs),
                      ItemDeNavegacao(
                        icone: Icons.add_chart_rounded,
                        titulo: 'Nova Inspeção',
                        detalhe: 'Funciona sem internet',
                        aoTocar: () =>
                            context.abrir(const InspecaoFormScreen()),
                      ),
                    ],
                    const SizedBox(height: AppEspacos.lg),
                    const TituloDeSecao('Fila de sincronização'),
                    const FilaDeSincronizacao(),
                    const SizedBox(height: AppEspacos.md),
                    BotaoDeSalvar(
                      rotulo: 'Sincronizar agora',
                      salvando: _sincronizando,
                      aoSalvar: _sincronizar,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
