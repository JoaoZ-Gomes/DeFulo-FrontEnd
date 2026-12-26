import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/auth/widgets/login_cabecalho.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:defulo/shared/widgets/botao_de_salvar.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerStatefulWidget {
  /// Preenche o e-mail quando a sessão expirou.
  final String? email;

  const LoginScreen({super.key, this.email});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(text: widget.email);
  final _senhaController = TextEditingController();
  bool _entrando = false;
  bool _senhaOculta = true;
  String? _erro;

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (_entrando || !_formKey.currentState!.validate()) return;
    setState(() {
      _entrando = true;
      _erro = null;
    });

    try {
      await ref
          .read(authStateProvider.notifier)
          .login(_emailController.text, _senhaController.text);
    } on FalhaDeLogin catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const LoginCabecalho(),
            ConteudoLimitado(
              largura: 440,
              child: Padding(
                padding: const EdgeInsets.all(AppEspacos.lg),
                child: Form(
                  key: _formKey,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (Navigator.of(context).canPop())
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _entrando
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.arrow_back, size: 18),
                              label: const Text('Continuar sem sincronizar'),
                            ),
                          ),
                        Semantics(
                          header: true,
                          child: Text('Bem-vindo de volta',
                              style: context.textos.headlineSmall),
                        ),
                        const SizedBox(height: AppEspacos.xxs),
                        Text(
                          'Faça login para acessar suas fazendas',
                          style: context.textos.bodyMedium!
                              .copyWith(color: context.cores.textoSuave),
                        ),
                        const SizedBox(height: AppEspacos.lg),
                        if (_erro != null) ...[
                          AvisoEmCaixa(
                            texto: _erro!,
                            icone: Icons.error_outline_rounded,
                            cor: context.cores.erro,
                          ),
                          const SizedBox(height: AppEspacos.md),
                        ],
                        DeFuloTextInput(
                          label: 'E-mail',
                          hint: 'seu.email@exemplo.com',
                          controller: _emailController,
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textCapitalization: TextCapitalization.none,
                          autofillHints: const [AutofillHints.username],
                          enabled: !_entrando,
                          validator:
                              Validadores.obrigatorio('Informe seu e-mail.'),
                        ),
                        const SizedBox(height: AppEspacos.md),
                        DeFuloTextInput(
                          label: 'Senha',
                          controller: _senhaController,
                          prefixIcon: Icons.lock_outline_rounded,
                          obscureText: _senhaOculta,
                          textCapitalization: TextCapitalization.none,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          enabled: !_entrando,
                          onSubmitted: (_) => _entrar(),
                          validator: (valor) => (valor ?? '').isEmpty
                              ? 'Informe sua senha.'
                              : null,
                          suffixIcon: IconButton(
                            icon: Icon(_senhaOculta
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            tooltip: _senhaOculta
                                ? 'Mostrar senha'
                                : 'Ocultar senha',
                            onPressed: () =>
                                setState(() => _senhaOculta = !_senhaOculta),
                          ),
                        ),
                        const SizedBox(height: AppEspacos.lg),
                        BotaoDeSalvar(
                          rotulo: 'Entrar',
                          salvando: _entrando,
                          aoSalvar: _entrar,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
