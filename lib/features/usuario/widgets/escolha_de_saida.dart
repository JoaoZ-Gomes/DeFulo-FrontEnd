import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:flutter/material.dart';

enum TipoDeSaida { manter, limpar }

/// Pergunta se os dados ficam no aparelho ao sair. Devolve null se desistir.
Future<TipoDeSaida?> escolherSaida(
  final BuildContext context, {
  required final int naoEnviados,
}) async {
  final situacao = switch (naoEnviados) {
    0 => '',
    1 => '1 alteração ainda não foi enviada ao servidor.\n\n',
    _ => '$naoEnviados alterações ainda não foram enviadas ao servidor.\n\n',
  };
  final escolha = await showDialog<TipoDeSaida>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Sair da conta?'),
      content: Text('${situacao}Você pode manter seus dados neste aparelho, '
          'para usar quando entrar de novo, ou apagá-los daqui. Se o aparelho '
          'não é seu, apague.'),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(TipoDeSaida.limpar),
          style: TextButton.styleFrom(foregroundColor: context.cores.erro),
          child: const Text('Sair e apagar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(TipoDeSaida.manter),
          child: const Text('Sair'),
        ),
      ],
    ),
  );
  if (escolha != TipoDeSaida.limpar || naoEnviados == 0 || !context.mounted) {
    return escolha;
  }
  final confirmou = await confirmar(
    context,
    titulo: 'Perder o que não foi enviado?',
    mensagem: '${situacao}Se você apagar agora, não dá para recuperar.',
    acao: 'Apagar mesmo assim',
    destrutiva: true,
  );
  return confirmou ? TipoDeSaida.limpar : null;
}
