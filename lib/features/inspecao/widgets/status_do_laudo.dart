import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Situação do envio do laudo, com o ícone e o texto da legenda.
enum StatusDoLaudo {
  enviado(
    Icons.cloud_done,
    'Sincronizado',
    'O laudo já está no servidor.',
  ),
  pendente(
    Icons.cloud_upload,
    'Aguardando envio',
    'Salvo no aparelho. Será enviado quando houver internet.',
  ),
  erro(
    Icons.cloud_off,
    'Erro no envio',
    'O servidor não aceitou. Veja o motivo em Status do Campo.',
  );

  final IconData icone;
  final String label;
  final String explicacao;

  const StatusDoLaudo(this.icone, this.label, this.explicacao);

  /// [codigo] é o valor gravado no banco local.
  static StatusDoLaudo deCodigo(final String codigo) => switch (codigo) {
        'SYNCED' => enviado,
        'ERROR' => erro,
        _ => pendente,
      };

  Color cor(final BuildContext context) => switch (this) {
        enviado => context.cores.sucesso,
        pendente => context.cores.aviso,
        erro => context.cores.erro,
      };
}
