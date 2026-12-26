import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/mensagem_de_estado.dart';
import 'package:flutter/material.dart';

/// Mostrado quando algo não carregou. A causa técnica vai só para o log.
class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorState({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: MensagemDeEstado(
          icone: Icons.error_outline,
          cor: context.cores.erro,
          titulo: 'Algo deu errado',
          mensagem: message,
          rotuloDaAcao: 'Tentar novamente',
          aoAgir: onRetry,
        ),
      );
}
