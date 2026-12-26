import 'package:flutter/material.dart';

import 'common_widgets.dart';

/// Tela mostrada no lugar de um formulário que o servidor recusaria.
class SemPermissao extends StatelessWidget {
  final String titulo;
  final String mensagem;

  const SemPermissao({super.key, required this.titulo, required this.mensagem});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: ErrorState(message: mensagem),
    );
  }
}
