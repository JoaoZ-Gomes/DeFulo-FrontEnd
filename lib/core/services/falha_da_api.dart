import 'package:defulo/core/services/auth_service.dart';
import 'package:defulo/core/services/servidor_acordando.dart';
import 'package:dio/dio.dart';

/// Motivo de uma chamada à API ter falhado, pronto para mostrar na tela.
///
/// Usa a mensagem do servidor quando houver; [padrao] cobre o resto.
String mensagemDaFalha(final Object erro, {required final String padrao}) {
  if (erro is! DioException) return padrao;
  if (erro.error is SessaoExpirada) {
    return 'Sua sessão expirou. Entre de novo para continuar.';
  }
  if (servidorAcordando(erro)) {
    return 'O servidor está ligando. Tente de novo em alguns minutos.';
  }
  final resposta = erro.response;
  if (resposta == null) {
    return 'Sem conexão com o servidor. Verifique a internet e tente novamente.';
  }
  final corpo = resposta.data;
  if (corpo is Map && corpo['mensagem'] is String) {
    return corpo['mensagem'] as String;
  }
  if (corpo is Map && corpo['campos'] is Map) {
    return (corpo['campos'] as Map).values.join('\n');
  }
  return padrao;
}
