import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/mensagem_de_estado.dart';
import 'package:flutter/material.dart';

/// Mostrado quando não há registros.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onAction;
  final String? actionLabel;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.onAction,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) => MensagemDeEstado(
        icone: icon,
        cor: context.cores.primaria,
        titulo: title,
        mensagem: message,
        rotuloDaAcao: actionLabel,
        aoAgir: onAction,
      );
}
