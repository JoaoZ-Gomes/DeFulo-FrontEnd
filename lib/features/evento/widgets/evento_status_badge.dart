import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Selo com a situação do evento.
class EventoStatusBadge extends StatelessWidget {
  final String status;

  const EventoStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) => switch (status) {
        'EXECUTADO' =>
          StatusBadge(label: 'Executado', cor: context.cores.sucesso),
        'CANCELADO' =>
          StatusBadge(label: 'Cancelado', cor: context.cores.textoSuave),
        _ => StatusBadge(label: 'Pendente', cor: context.cores.aviso),
      };
}
