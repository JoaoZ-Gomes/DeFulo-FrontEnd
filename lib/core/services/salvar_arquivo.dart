import 'package:flutter/services.dart';

/// Abre o seletor do Android para a pessoa escolher onde guardar um arquivo.
class SalvarArquivo {
  static const canal = MethodChannel('defulo/arquivos');

  const SalvarArquivo();

  /// Devolve `false` se a pessoa desistir. Onde não há seletor, lança
  /// [MissingPluginException].
  Future<bool> salvar({
    required final String nome,
    required final String tipo,
    required final String conteudo,
  }) async =>
      await canal.invokeMethod<bool>(
          'salvar', {'nome': nome, 'tipo': tipo, 'conteudo': conteudo}) ??
      false;
}
