import 'package:defulo/core/providers/sync_status_provider.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/talhao/providers/talhao_providers.dart';
import 'package:defulo/features/usuario/providers/saida_provider.dart';
import 'package:defulo/features/usuario/screens/editar_dados_screen.dart';
import 'package:defulo/features/usuario/screens/meus_dados_screen.dart';
import 'package:defulo/features/usuario/screens/trocar_senha_screen.dart';
import 'package:defulo/features/usuario/screens/usuarios_screen.dart';
import 'package:defulo/features/usuario/widgets/escolha_de_saida.dart';
import 'package:defulo/features/usuario/widgets/escolha_de_tema.dart';
import 'package:defulo/features/usuario/widgets/perfil_cabecalho.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/widgets/cartao_de_total.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:defulo/shared/widgets/item_de_navegacao.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Dados da pessoa conectada, aparência e saída da conta.
class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  Future<void> _sair(final BuildContext context, final WidgetRef ref) async {
    // Lidos antes: ao sair, esta tela deixa de existir.
    final auth = ref.read(authStateProvider.notifier);
    final saida = ref.read(saidaProvider);
    try {
      final naoEnviados = await ref.read(pendingSyncCountProvider.future);
      if (!context.mounted) return;
      final escolha = await escolherSaida(context, naoEnviados: naoEnviados);
      if (escolha == null) return;
      await (escolha == TipoDeSaida.limpar
          ? saida.sairELimpar()
          : auth.logout());
    } catch (e) {
      Logger().e('Falha ao sair da conta', error: e);
      if (context.mounted) {
        mostrarAviso(context, 'Não foi possível sair. Tente de novo.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = ref.watch(authStateProvider).valueOrNull;
    // Já carregado quando a pessoa tocar em sair.
    ref.watch(pendingSyncCountProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            PerfilCabecalho(
              nome: usuario?.nome ?? '',
              papel: usuario?.perfilDescricao ?? '',
            ),
            Padding(
              padding: const EdgeInsets.all(AppEspacos.md),
              child: ConteudoLimitado(
                largura: AppLarguras.formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TituloDeSecao(
                      'Informações Pessoais',
                      acao: usuario == null
                          ? null
                          : TextButton(
                              onPressed: () => context.abrir(
                                  EditarDadosScreen(usuarioId: usuario.id)),
                              child: const Text('Editar'),
                            ),
                    ),
                    DeFuloCard(
                      child: Column(
                        children: [
                          InfoTile(
                            label: 'E-mail',
                            value: usuario?.email ?? 'Não informado',
                            icon: Icons.email_outlined,
                          ),
                          const SizedBox(height: AppEspacos.md),
                          InfoTile(
                            label: 'Perfil',
                            value: usuario?.perfilDescricao ?? 'Não informado',
                            icon: Icons.badge_outlined,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppEspacos.lg),
                    if (usuario?.podeGerenciarUsuarios ?? false) ...[
                      const TituloDeSecao('Administração'),
                      ItemDeNavegacao(
                        icone: Icons.group_outlined,
                        titulo: 'Usuários',
                        detalhe: 'Aprovar cadastros e vincular talhões',
                        aoTocar: () => context.abrir(const UsuariosScreen()),
                      ),
                      const SizedBox(height: AppEspacos.lg),
                    ],
                    if (usuario != null) ...[
                      const TituloDeSecao('Conta'),
                      ItemDeNavegacao(
                        icone: Icons.lock_outline_rounded,
                        titulo: 'Trocar senha',
                        detalhe: 'Desconecta os outros aparelhos',
                        aoTocar: () => context.abrir(const TrocarSenhaScreen()),
                      ),
                      const SizedBox(height: AppEspacos.xs),
                      ItemDeNavegacao(
                        icone: Icons.privacy_tip_outlined,
                        titulo: 'Meus dados',
                        detalhe: 'Ver, baixar ou excluir',
                        aoTocar: () => context
                            .abrir(MeusDadosScreen(usuarioId: usuario.id)),
                      ),
                      const SizedBox(height: AppEspacos.lg),
                    ],
                    const TituloDeSecao('Estatísticas'),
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
                      ],
                    ),
                    const SizedBox(height: AppEspacos.lg),
                    const TituloDeSecao('Tema'),
                    const EscolhaDeTema(),
                    const SizedBox(height: AppEspacos.lg),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.cores.erro,
                        side: BorderSide(color: context.cores.erro, width: 1.5),
                      ),
                      onPressed: () => _sair(context, ref),
                      icon: const Icon(Icons.logout),
                      label: const Text('Sair da Conta'),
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
