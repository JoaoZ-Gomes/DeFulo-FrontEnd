import 'package:defulo/core/services/api_client.dart';
import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/falha_da_api.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/campo_de_senha.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Troca da própria senha. Precisa de internet.
class TrocarSenhaScreen extends ConsumerStatefulWidget {
  const TrocarSenhaScreen({super.key});

  @override
  ConsumerState<TrocarSenhaScreen> createState() => _TrocarSenhaScreenState();
}

class _TrocarSenhaScreenState extends ConsumerState<TrocarSenhaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _atual = TextEditingController();
  final _nova = TextEditingController();
  final _repeticao = TextEditingController();
  bool _salvando = false;

  @override
  void dispose() {
    _atual.dispose();
    _nova.dispose();
    _repeticao.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_salvando || !_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await ref.read(authStateProvider.notifier).trocarSenha(
            ref.read(dioProvider),
            atual: _atual.text,
            nova: _nova.text,
          );
    } catch (e) {
      Logger().w('Troca de senha recusada', error: e);
      if (!mounted) return;
      setState(() => _salvando = false);
      mostrarAviso(
        context,
        mensagemDaFalha(e, padrao: 'Não foi possível trocar a senha agora.'),
      );
      return;
    }
    if (!mounted) return;
    mostrarAviso(context, 'Senha trocada.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FormularioPadrao(
      titulo: 'Trocar Senha',
      contexto: 'Se sua conta estiver aberta em outros aparelhos, eles '
          'precisarão entrar com a senha nova.',
      formKey: _formKey,
      rotuloDeSalvar: 'Trocar Senha',
      salvando: _salvando,
      aoSalvar: _salvar,
      campos: [
        CampoDeSenha(
          label: 'Senha atual',
          controller: _atual,
          autofillHints: const [AutofillHints.password],
          validator: (valor) =>
              (valor ?? '').isEmpty ? 'Informe sua senha atual.' : null,
        ),
        CampoDeSenha(
          label: 'Senha nova',
          controller: _nova,
          autofillHints: const [AutofillHints.newPassword],
          validator: Validadores.senhaNova(),
        ),
        CampoDeSenha(
          label: 'Repita a senha nova',
          controller: _repeticao,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _salvar(),
          validator: (valor) =>
              valor == _nova.text ? null : 'As senhas não são iguais.',
        ),
      ],
    );
  }
}
