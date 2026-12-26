import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/falha_da_api.dart';
import 'package:defulo/features/usuario/model/conta.dart';
import 'package:defulo/features/usuario/providers/conta_providers.dart';
import 'package:defulo/features/usuario/widgets/conta_card.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/lista_de_cards.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/sem_permissao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Contas do sistema, para o administrador. Precisa de internet.
class UsuariosScreen extends ConsumerStatefulWidget {
  const UsuariosScreen({super.key});

  @override
  ConsumerState<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends ConsumerState<UsuariosScreen> {
  final _ocupadas = <int>{};

  ContaRepository get _contas => ref.read(contaRepositoryProvider);

  /// Faz a [acao] no servidor e mostra a lista já atualizada.
  Future<void> _alterar(final Conta conta, final Future<void> Function() acao,
      final String sucesso) async {
    if (!_ocupadas.add(conta.id)) return;
    setState(() {});
    String aviso;
    try {
      await acao();
      aviso = sucesso;
    } catch (e) {
      Logger().w('Alteração de conta recusada', error: e);
      aviso =
          mensagemDaFalha(e, padrao: 'Não foi possível salvar. Tente de novo.');
    }
    if (!mounted) return;
    ref.invalidate(contasProvider);
    try {
      await ref.read(contasProvider.future);
    } catch (_) {
      // A própria tela mostra que a lista não carregou.
    }
    if (!mounted) return;
    setState(() => _ocupadas.remove(conta.id));
    mostrarAviso(context, aviso);
  }

  Future<void> _aprovar(final Conta conta) => _alterar(conta,
      () => _contas.aprovar(conta.id), '${conta.nome} já pode entrar no app.');

  Future<void> _recusar(final Conta conta) async {
    final confirmou = await confirmar(
      context,
      titulo: 'Recusar cadastro?',
      mensagem: 'O cadastro de ${conta.nome} será apagado. Para tentar de '
          'novo, a pessoa precisará criar outra conta.',
      acao: 'Recusar',
      destrutiva: true,
    );
    if (!confirmou) return;
    await _alterar(
        conta, () => _contas.recusar(conta.id), 'Cadastro recusado.');
  }

  Future<void> _vincular(final Conta conta) async {
    final List<TalhaoDoServidor> talhoes;
    try {
      talhoes = await ref.read(talhoesDoServidorProvider.future);
    } catch (e) {
      Logger().e('Falha ao ler os talhões', error: e);
      if (mounted) {
        mostrarAviso(context, 'Não foi possível carregar os talhões.');
      }
      return;
    }
    if (!mounted) return;
    if (talhoes.isEmpty) {
      mostrarAviso(context, 'Ainda não há talhões sincronizados.');
      return;
    }
    final talhao = await escolherEmLista(
      context,
      titulo: 'Talhão de ${conta.nome}',
      itens: talhoes,
      icone: Icons.grid_on,
      nome: (t) => t.nome,
      detalhe: (t) => t.fazenda,
    );
    if (talhao == null) return;
    await _alterar(conta, () => _contas.vincularTalhao(conta.id, talhao.id),
        '${conta.nome} agora acompanha o talhão ${talhao.nome}.');
  }

  String? _nomeDoTalhao(final int? id, final List<TalhaoDoServidor> talhoes) {
    if (id == null) return null;
    for (final t in talhoes) {
      if (t.id == id) return '${t.nome} · ${t.fazenda}';
    }
    return 'Vinculado, mas ainda não sincronizado neste aparelho';
  }

  @override
  Widget build(BuildContext context) {
    final permitido = ref.watch(authStateProvider
        .select((a) => a.valueOrNull?.podeGerenciarUsuarios ?? false));
    if (!permitido) {
      return const SemPermissao(
        titulo: 'Usuários',
        mensagem: 'Só administradores podem ver as contas.',
      );
    }
    final talhoes = ref.watch(talhoesDoServidorProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Usuários')),
      body: ref.watch(contasProvider).when(
            // Mantém a lista na tela enquanto ela é atualizada.
            skipLoadingOnRefresh: true,
            loading: () =>
                const LoadingState(message: 'Carregando usuários...'),
            error: (erro, _) => ErrorState(
              message: mensagemDaFalha(erro,
                  padrao: 'Não foi possível carregar os usuários.'),
              onRetry: () => ref.invalidate(contasProvider),
            ),
            data: (contas) => contas.isEmpty
                ? const EmptyState(
                    icon: Icons.group_outlined,
                    title: 'Nenhum usuário',
                    message: 'As contas criadas aparecem aqui.',
                  )
                : ListaDeCards(
                    itens: contas,
                    aoAtualizar: () => ref
                        .refresh(contasProvider.future)
                        .then<void>((_) {}, onError: (_) {}),
                    construir: (conta) => ContaCard(
                      conta: conta,
                      talhao: _nomeDoTalhao(conta.talhaoId, talhoes),
                      ocupada: _ocupadas.contains(conta.id),
                      aoAprovar: () => _aprovar(conta),
                      aoRecusar: () => _recusar(conta),
                      aoVincular: () => _vincular(conta),
                    ),
                  ),
          ),
    );
  }
}
