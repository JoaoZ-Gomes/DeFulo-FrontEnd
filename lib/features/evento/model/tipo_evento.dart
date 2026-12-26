import 'package:flutter/material.dart';

/// Atividades de manejo que o app registra. [codigo] é o valor gravado.
enum TipoEvento {
  irrigacao('IRRIGACAO', 'Irrigação', '💧', Icons.water_drop),
  adubacao('ADUBACAO', 'Adubação', '🌿', Icons.spa),
  pulverizacao('PULVERIZACAO', 'Pulverização', '🚜', Icons.sanitizer),
  colheita('COLHEITA', 'Colheita', '🌾', Icons.agriculture),
  plantio('PLANTIO', 'Plantio', '🌱', Icons.eco),
  capina('CAPINA', 'Capina', '🍃', Icons.nature);

  final String codigo;
  final String label;
  final String emoji;
  final IconData icone;

  const TipoEvento(this.codigo, this.label, this.emoji, this.icone);

  static TipoEvento? deCodigo(final String codigo) =>
      values.where((tipo) => tipo.codigo == codigo).firstOrNull;

  /// Nome para a tela; um tipo desconhecido aparece como veio.
  static String labelDe(final String codigo) =>
      deCodigo(codigo)?.label ?? codigo;

  static IconData iconeDe(final String codigo) =>
      deCodigo(codigo)?.icone ?? Icons.event;
}
