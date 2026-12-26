import 'package:defulo/core/providers/database_provider.dart';
import 'package:defulo/core/providers/sync_status_provider.dart';
import 'package:defulo/core/services/falha_da_api.dart';
import 'package:defulo/core/services/salvar_arquivo.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/usuario/model/conta.dart';
import 'package:defulo/features/usuario/model/copia_dos_dados.dart';
import 'package:defulo/features/usuario/providers/conta_providers.dart';
import 'package:defulo/features/usuario/providers/saida_provider.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// O que o cadastro guarda sobre a pessoa, com cópia e exclusão da conta.
class MeusDadosScreen extends ConsumerStatefulWidget {
  final int usuarioId;

  const MeusDadosScreen({super.key, required this.usuarioId});

  @override
  ConsumerState<MeusDadosScreen> createState() => _MeusDadosScreenState();
}

class _MeusDadosScreenState extends ConsumerState<MeusDadosScreen> {
  bool _ocupada = false;

  Future<void> _baixar(final Conta conta) async {
    setState(() => _ocupada = true);
    String? aviso;
    try {
      final db = await ref.read(deFuloDatabaseProvider.future);
      final copia = await copiaDosDados(conta, db);
      try {
        final salvou = await const SalvarArquivo().salvar(
          nome: 'meus-dados-defulo.json',
          tipo: 'application/json',
          conteudo: copia,
        );
        if (salvou) aviso = 'Cópia salva.';
      } on MissingPluginException {
        await Clipboard.setData(ClipboardData(text: copia));
        aviso = 'Dados copiados. Cole onde quiser guardar.';
      }
    } catch (e) {
      Logger().e('Falha ao gerar a cópia dos dados', error: e);
      aviso = 'Não foi possível gerar a cópia. Tente de novo.';
    }
    if (!mounted) return;
    setState(() => _ocupada = false);
    if (aviso != null) mostrarAviso(context, aviso);
  }

  /// Sem nenhum administrador, ninguém mais aprovaria cadastros.
  Future<bool> _ehUnicoAdministrador(final Conta conta) async {
    if (conta.perfil != 'ADM') return false;
    final contas = await ref.read(contaRepositoryProvider).listar();
    return !contas.any((c) => c.perfil == 'ADM' && c.id != conta.id);
  }

  Future<void> _excluir(final Conta conta) async {
    setState(() => _ocupada = true);
    try {
      final naoEnviados = await ref.read(pendingSyncCountProvider.future);
      if (await _ehUnicoAdministrador(conta)) {
        if (mounted) {
          mostrarAviso(
              context,
              'Você é o único administrador. Outra pessoa precisa assumir '
              'antes de excluir esta conta.');
        }
        return;
      }
      if (!mounted) return;
      final confirmou = await confirmar(
        context,
        titulo: 'Excluir sua conta?',
        mensagem: 'Seu cadastro será apagado do servidor, e os dados deste app '
            'serão apagados deste aparelho.'
            '${naoEnviados > 0 ? ' O que ainda não foi enviado será perdido.' : ''}'
            ' Não dá para desfazer.',
        acao: 'Excluir conta',
        destrutiva: true,
      );
      if (!confirmou) return;
      // Ao sair, o app fecha esta tela e volta ao login.
      await ref.read(saidaProvider).excluirConta();
    } catch (e) {
      Logger().w('Exclusão de conta não concluída', error: e);
      if (!mounted) return;
      final temRegistros = e is DioException && e.response?.statusCode == 409;
      mostrarAviso(
        context,
        temRegistros
            ? conta.perfil == 'PRODUTOR'
                ? 'Sua conta ainda tem fazendas. Exclua as fazendas antes de '
                    'excluir a conta.'
                : 'Sua conta ainda tem laudos registrados. Fale com um '
                    'administrador.'
            : mensagemDaFalha(e, padrao: 'Não foi possível excluir a conta.'),
      );
    } finally {
      if (mounted) setState(() => _ocupada = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Já carregado quando a pessoa tocar em excluir.
    ref.watch(pendingSyncCountProvider);
    final provider = contaPorIdProvider(widget.usuarioId);

    return Scaffold(
      appBar: AppBar(title: const Text('Meus Dados')),
      body: ref.watch(provider).when(
            loading: () =>
                const LoadingState(message: 'Carregando seus dados...'),
            error: (erro, _) => ErrorState(
              message: mensagemDaFalha(erro,
                  padrao: 'Não foi possível carregar seus dados.'),
              onRetry: () => ref.invalidate(provider),
            ),
            data: _conteudo,
          ),
    );
  }

  Widget _conteudo(final Conta conta) {
    String ou(final String? valor) =>
        (valor ?? '').isEmpty ? 'Não informado' : valor!;
    final criadaEm = conta.criadaEm;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppEspacos.md),
      child: ConteudoLimitado(
        largura: AppLarguras.formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TituloDeSecao('O que seu cadastro guarda'),
            DeFuloCard(
              child: Column(
                children: [
                  for (final (rotulo, valor, icone) in [
                    ('Nome', conta.nome, Icons.person_outline),
                    ('E-mail', conta.email, Icons.email_outlined),
                    ('Telefone', ou(conta.telefone), Icons.phone_outlined),
                    ('CPF', ou(conta.cpf), Icons.badge_outlined),
                    if (conta.ehEngenheiro)
                      ('CREA', ou(conta.crea), Icons.verified_outlined),
                    ('Perfil', conta.perfilDescricao, Icons.work_outline),
                    (
                      'Conta criada em',
                      criadaEm == null
                          ? 'Não informado'
                          : Formatos.data(criadaEm),
                      Icons.event_outlined
                    ),
                  ])
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppEspacos.xs),
                      child: InfoTile(label: rotulo, value: valor, icon: icone),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppEspacos.lg),
            const TituloDeSecao('Cópia dos dados'),
            Text(
              conta.perfil == 'PRODUTOR'
                  ? 'Um arquivo com seu cadastro e as fazendas, talhões, eventos '
                      'e laudos que estão neste aparelho.'
                  : 'Um arquivo com seu cadastro.',
              style: context.textos.bodyMedium,
            ),
            const SizedBox(height: AppEspacos.sm),
            OutlinedButton.icon(
              onPressed: _ocupada ? null : () => _baixar(conta),
              icon: const Icon(Icons.download_outlined),
              label: const Text('Baixar meus dados'),
            ),
            const SizedBox(height: AppEspacos.lg),
            const TituloDeSecao('Excluir conta'),
            Text(
              'Apaga seu cadastro do servidor e os dados deste aparelho.',
              style: context.textos.bodyMedium,
            ),
            const SizedBox(height: AppEspacos.sm),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: context.cores.erro,
                side: BorderSide(color: context.cores.erro, width: 1.5),
              ),
              onPressed: _ocupada ? null : () => _excluir(conta),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Excluir minha conta'),
            ),
          ],
        ),
      ),
    );
  }
}
