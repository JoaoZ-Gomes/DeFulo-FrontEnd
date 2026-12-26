import 'package:defulo/core/repository/exclusao_recusada.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/fazenda/providers/fazenda_providers.dart';
import 'package:defulo/features/fazenda/screens/fazenda_detail_screen.dart';
import 'package:defulo/features/fazenda/screens/nova_fazenda_screen.dart';
import 'package:defulo/features/fazenda/widgets/fazenda_card.dart';
import 'package:defulo/features/talhao/screens/talhoes_screen.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/navegacao.dart';
import 'package:defulo/shared/sincronizar.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/lista_de_cards.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Lista de fazendas, com busca por nome ou local.
class FazendasScreen extends ConsumerStatefulWidget {
  const FazendasScreen({super.key});

  @override
  ConsumerState<FazendasScreen> createState() => _FazendasScreenState();
}

class _FazendasScreenState extends ConsumerState<FazendasScreen> {
  final _buscaController = TextEditingController();
  bool _buscando = false;

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  void _alternarBusca() => setState(() {
        _buscaController.clear();
        _buscando = !_buscando;
      });

  bool _combina(final FazendaLocal fazenda) {
    final busca = _buscaController.text.trim().toLowerCase();
    return fazenda.nome.toLowerCase().contains(busca) ||
        (fazenda.localizacao ?? '').toLowerCase().contains(busca);
  }

  Future<void> _excluir(final FazendaLocal fazenda) async {
    final confirmou = await confirmar(
      context,
      titulo: 'Excluir fazenda?',
      mensagem:
          'Esta ação vai remover "${fazenda.nome}". Não é possível desfazer.',
      acao: 'Excluir',
      destrutiva: true,
    );
    if (!confirmou) return;

    String aviso;
    try {
      final repo = await ref.read(fazendaRepositoryProvider.future);
      await repo.deletar(fazenda.id!);
      aviso = 'Fazenda "${fazenda.nome}" excluída.';
    } on ExclusaoRecusada catch (e) {
      aviso = e.mensagem;
    } catch (e) {
      Logger().e('Falha ao excluir a fazenda', error: e);
      aviso = 'Não foi possível excluir a fazenda.';
    }
    if (mounted) mostrarAviso(context, aviso);
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.watch(authStateProvider).valueOrNull;
    final podeCadastrar = usuario?.podeCadastrarFazenda ?? false;
    final podeAlterar = usuario?.podeAlterarFazendas ?? false;
    void novaFazenda() => context.abrir(const NovaFazendaScreen());

    return Scaffold(
      appBar: AppBar(
        title: _buscando
            ? TextField(
                controller: _buscaController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: AppMarca.sobreMarca),
                cursorColor: AppMarca.sobreMarca,
                decoration: const InputDecoration(
                  hintText: 'Buscar por nome ou local',
                  hintStyle: TextStyle(color: AppMarca.sobreMarca),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : const Text('Fazendas'),
        actions: [
          IconButton(
            icon: Icon(_buscando ? Icons.close : Icons.search),
            tooltip: _buscando ? 'Fechar busca' : 'Buscar fazenda',
            onPressed: _alternarBusca,
          ),
        ],
      ),
      body: ref.watch(todasFazendasProvider).when(
            loading: () =>
                const LoadingState(message: 'Carregando fazendas...'),
            error: (_, __) => ErrorState(
              message: 'Não foi possível carregar as fazendas.',
              onRetry: () => ref.invalidate(todasFazendasProvider),
            ),
            data: (fazendas) {
              if (fazendas.isEmpty) {
                return EmptyState(
                  icon: Icons.location_city_outlined,
                  title: 'Nenhuma fazenda cadastrada',
                  message: podeCadastrar
                      ? 'Cadastre sua primeira fazenda para começar a '
                          'monitorar talhões e eventos.'
                      : 'Pelo app, a fazenda é cadastrada pelo próprio '
                          'produtor.',
                  actionLabel: 'Nova Fazenda',
                  onAction: podeCadastrar ? novaFazenda : null,
                );
              }

              final filtradas = fazendas.where(_combina).toList();
              if (filtradas.isEmpty) {
                return const EmptyState(
                  icon: Icons.search_off,
                  title: 'Nenhum resultado',
                  message: 'Nenhuma fazenda encontrada para essa busca.',
                );
              }
              return ListaDeCards(
                itens: filtradas,
                aoAtualizar: () => sincronizarAgora(context, ref),
                construir: (fazenda) => FazendaCard(
                  fazenda: fazenda,
                  aoAbrir: () => context
                      .abrir(FazendaDetailScreen(fazendaId: fazenda.id!)),
                  aoVerTalhoes: () =>
                      context.abrir(TalhoesScreen(fazendaId: fazenda.id)),
                  aoEditar: podeAlterar
                      ? () => context
                          .abrir(NovaFazendaScreen(fazendaExistente: fazenda))
                      : null,
                  aoExcluir: podeAlterar ? () => _excluir(fazenda) : null,
                ),
              );
            },
          ),
      floatingActionButton: podeCadastrar
          ? FloatingActionButton(
              heroTag: null,
              tooltip: 'Nova fazenda',
              onPressed: novaFazenda,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
