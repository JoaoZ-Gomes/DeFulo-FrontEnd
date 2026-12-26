import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/mensagem_de_estado.dart';
import 'package:flutter/material.dart';

/// Tela mostrada no lugar de um formulário que o servidor recusaria.
class SemPermissao extends StatelessWidget {
  final String titulo;
  final String mensagem;

  const SemPermissao({super.key, required this.titulo, required this.mensagem});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: MensagemDeEstado(
        icone: Icons.lock_outline,
        cor: context.cores.aviso,
        titulo: 'Sem permissão',
        mensagem: mensagem,
      ),
    );
  }
}
