import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/falha_da_api.dart';
import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/auth/model/cadastro.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:defulo/shared/widgets/campo_de_senha.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:defulo/shared/widgets/grade_de_opcoes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Cadastro de produtor, engenheiro ou RTV. Precisa de internet.
class CriarContaScreen extends ConsumerStatefulWidget {
  const CriarContaScreen({super.key});

  @override
  ConsumerState<CriarContaScreen> createState() => _CriarContaScreenState();
}

class _CriarContaScreenState extends ConsumerState<CriarContaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  final _crea = TextEditingController();
  final _senha = TextEditingController();
  final _repeticao = TextEditingController();
  TipoDeConta _tipo = TipoDeConta.produtor;
  bool _criando = false;

  @override
  void dispose() {
    for (final campo in [
      _nome,
      _email,
      _telefone,
      _crea,
      _senha,
      _repeticao,
    ]) {
      campo.dispose();
    }
    super.dispose();
  }

  static String? _ouNulo(final String texto) => texto.isEmpty ? null : texto;

  Future<void> _criar() async {
    if (_criando || !_formKey.currentState!.validate()) return;
    setState(() => _criando = true);

    final cadastro = Cadastro(
      tipo: _tipo,
      nome: _nome.text.trim(),
      email: _email.text.trim(),
      senha: _senha.text,
      telefone: _ouNulo(_telefone.text.trim()),
      crea: _ouNulo(_crea.text.trim()),
    );
    try {
      await cadastro.enviar(ref.read(authDioProvider));
    } catch (e) {
      Logger().w('Cadastro recusado', error: e);
      if (!mounted) return;
      setState(() => _criando = false);
      mostrarAviso(
        context,
        mensagemDaFalha(e, padrao: 'Não foi possível criar a conta agora.'),
      );
      return;
    }
    if (!mounted) return;

    if (cadastro.tipo.precisaDeAprovacao) {
      mostrarAviso(
        context,
        'Conta criada. Você poderá entrar assim que um administrador aprovar.',
      );
      Navigator.of(context).pop();
      return;
    }
    try {
      // Ao entrar, o app fecha esta tela e abre o painel.
      await ref
          .read(authStateProvider.notifier)
          .login(cadastro.email, cadastro.senha);
    } on FalhaDeLogin {
      if (!mounted) return;
      mostrarAviso(context, 'Conta criada. Entre com seu e-mail e senha.');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormularioPadrao(
      titulo: 'Criar Conta',
      contexto: 'Qual é o seu perfil?',
      formKey: _formKey,
      rotuloDeSalvar: 'Criar Conta',
      salvando: _criando,
      aoSalvar: _criar,
      campos: [
        GradeDeOpcoes(
          opcoes: TipoDeConta.values,
          selecionada: _tipo,
          emoji: (tipo) => tipo.emoji,
          label: (tipo) => tipo.label,
          aoEscolher: (tipo) => setState(() => _tipo = tipo),
        ),
        if (_tipo.precisaDeAprovacao)
          AvisoEmCaixa(
            texto: 'Um administrador precisa aprovar este cadastro antes do '
                'primeiro acesso.',
            icone: Icons.info_outline,
            cor: context.cores.aviso,
          ),
        DeFuloTextInput(
          label: 'Nome completo',
          controller: _nome,
          prefixIcon: Icons.person_outline,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          maxLength: 100,
          validator: Validadores.minimo(
              3, 'Informe seu nome, com pelo menos 3 letras.'),
        ),
        DeFuloTextInput(
          label: 'E-mail',
          hint: 'seu.email@exemplo.com',
          controller: _email,
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textCapitalization: TextCapitalization.none,
          autofillHints: const [AutofillHints.email],
          maxLength: 150,
          validator: Validadores.email(),
        ),
        DeFuloTextInput(
          label: 'Telefone (opcional)',
          hint: 'Ex.: (74) 99999-0000',
          controller: _telefone,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          maxLength: 20,
        ),
        if (_tipo == TipoDeConta.engenheiro)
          DeFuloTextInput(
            label: 'CREA (opcional, necessário para o PDF do laudo)',
            hint: 'Ex.: BA-12345/D',
            controller: _crea,
            prefixIcon: Icons.verified_outlined,
            textCapitalization: TextCapitalization.characters,
            maxLength: 30,
          ),
        CampoDeSenha(
          controller: _senha,
          autofillHints: const [AutofillHints.newPassword],
          validator: Validadores.senhaNova(),
        ),
        CampoDeSenha(
          label: 'Repita a senha',
          controller: _repeticao,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _criar(),
          validator: (valor) =>
              valor == _senha.text ? null : 'As senhas não são iguais.',
        ),
      ],
    );
  }
}
