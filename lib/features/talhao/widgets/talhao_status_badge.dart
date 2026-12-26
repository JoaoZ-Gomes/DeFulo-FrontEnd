import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Selo com a situação do talhão.
class TalhaoStatusBadge extends StatelessWidget {
  final String? status;

  const TalhaoStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) => switch (status) {
        'ATIVO' => StatusBadge(label: 'Ativo', cor: context.cores.sucesso),
        'INATIVO' =>
          StatusBadge(label: 'Inativo', cor: context.cores.textoSuave),
        'PREPARACAO' =>
          StatusBadge(label: 'Em preparação', cor: context.cores.aviso),
        _ => StatusBadge(label: 'Desconhecido', cor: context.cores.textoSuave),
      };
}
