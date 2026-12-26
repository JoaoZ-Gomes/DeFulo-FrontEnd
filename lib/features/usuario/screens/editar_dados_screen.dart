import 'dart:async';

import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/falha_da_api.dart';
import 'package:defulo/core/sync/sync_providers.dart';
import 'package:defulo/features/usuario/model/conta.dart';
import 'package:defulo/features/usuario/providers/conta_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:defulo/shared/widgets/loading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Nome e telefone da pessoa conectada. Precisa de internet.
class EditarDadosScreen extends ConsumerWidget {
  final int usuarioId;

  const EditarDadosScreen({super.key, required this.usuarioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget moldura(final Widget corpo) => Scaffold(
        appBar: AppBar(title: const Text('Editar Dados')), body: corpo);

    return ref.watch(contaPorIdProvider(usuarioId)).when(
          loading: () =>
              moldura(const LoadingState(message: 'Carregando seus dados...')),
          error: (erro, _) => moldura(ErrorState(
            message: mensagemDaFalha(erro,
                padrao: 'Não foi possível carregar seus dados.'),
            onRetry: () => ref.invalidate(contaPorIdProvider(usuarioId)),
          )),
          data: (conta) => _Formulario(conta),
        );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  final Conta conta;

  const _Formulario(this.conta);

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.conta.nome);
  late final _telefone = TextEditingController(text: widget.conta.telefone);
  late final _crea = TextEditingController(text: widget.conta.crea);
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    _crea.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_salvando || !_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    final auth = ref.read(authStateProvider.notifier);
    final nome = _nome.text.trim();
    try {
      await ref.read(contaRepositoryProvider).atualizarDados(
            widget.conta.id,
            nome: nome,
            telefone: _telefone.text.trim(),
            crea: widget.conta.ehEngenheiro ? _crea.text.trim() : null,
          );
      await auth.atualizarNome(nome);
    } catch (e) {
      Logger().w('Dados recusados', error: e);
      if (!mounted) return;
      setState(() => _salvando = false);
      mostrarAviso(
        context,
        mensagemDaFalha(e, padrao: 'Não foi possível salvar seus dados.'),
      );
      return;
    }
    if (!mounted) return;
    // Os laudos já recebidos voltam com o nome e o CREA novos.
    if (widget.conta.ehEngenheiro) {
      unawaited(ref
          .read(sincronizacaoProvider.future)
          .then((servico) => servico.syncNow())
          .then<void>((_) {}, onError: (Object e) => Logger().w('$e')));
    }
    mostrarAviso(context, 'Dados atualizados.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FormularioPadrao(
      titulo: 'Editar Dados',
      formKey: _formKey,
      rotuloDeSalvar: 'Salvar Alterações',
      salvando: _salvando,
      aoSalvar: _salvar,
      campos: [
        DeFuloTextInput(
          label: 'Nome completo',
          controller: _nome,
          prefixIcon: Icons.person_outline,
          textCapitalization: TextCapitalization.words,
          maxLength: 100,
          validator: Validadores.minimo(
              3, 'Informe seu nome, com pelo menos 3 letras.'),
        ),
        DeFuloTextInput(
          label: 'Telefone (opcional)',
          hint: 'Ex.: (74) 99999-0000',
          controller: _telefone,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          maxLength: 20,
        ),
        if (widget.conta.ehEngenheiro)
          DeFuloTextInput(
            label: 'CREA (necessário para o PDF do laudo)',
            hint: 'Ex.: BA-12345/D',
            controller: _crea,
            prefixIcon: Icons.verified_outlined,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            maxLength: 30,
          ),
      ],
    );
  }
}
