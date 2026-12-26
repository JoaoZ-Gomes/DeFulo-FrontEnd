import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:flutter/material.dart';

/// Cor de cada nível de infestação, legível no tema claro e no escuro.
extension CorDoNivel on NivelInfestacao {
  Color cor(final BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    return Color(switch (this) {
      NivelInfestacao.ausente => escuro ? 0xFF81C784 : 0xFF256B2A,
      NivelInfestacao.baixo => escuro ? 0xFFC5E1A5 : 0xFF4F6614,
      NivelInfestacao.medio => escuro ? 0xFFFFD180 : 0xFF7A5200,
      NivelInfestacao.alto => escuro ? 0xFFFFAB91 : 0xFFA83800,
      NivelInfestacao.critico => escuro ? 0xFFF2A09B : 0xFFB71C1C,
    });
  }
}
