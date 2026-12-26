import 'package:flutter/material.dart';

extension Navegacao on BuildContext {
  /// Abre [tela] por cima da atual.
  Future<void> abrir(final Widget tela) =>
      Navigator.of(this).push(MaterialPageRoute<void>(builder: (_) => tela));
}
