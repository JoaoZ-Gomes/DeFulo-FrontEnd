import 'package:defulo/shared/formatos.dart';

typedef Validador = String? Function(String?);

/// Validações dos campos, com os mesmos limites do servidor: o que passa aqui
/// não é recusado na sincronização.
abstract final class Validadores {
  static Validador obrigatorio(final String mensagem) =>
      (final valor) => (valor ?? '').trim().isEmpty ? mensagem : null;

  static Validador minimo(final int letras, final String mensagem) =>
      (final valor) => (valor ?? '').trim().length < letras ? mensagem : null;

  static final _formatoDeEmail = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static Validador email() =>
      (final valor) => _formatoDeEmail.hasMatch((valor ?? '').trim())
          ? null
          : 'Informe um e-mail válido. Ex.: nome@exemplo.com';

  static Validador senhaNova() => (final valor) => (valor ?? '').length < 6
      ? 'A senha precisa ter pelo menos 6 caracteres.'
      : null;

  /// Campo opcional; se preenchido, confere os dígitos verificadores.
  static Validador cpf() => (final valor) {
        final numeros = Formatos.soNumeros(valor ?? '');
        if ((valor ?? '').trim().isEmpty) return null;
        return _cpfValido(numeros) ? null : 'CPF inválido. Confira os números.';
      };

  static bool _cpfValido(final String cpf) {
    if (cpf.length != 11 || RegExp(r'^(\d)\1+$').hasMatch(cpf)) return false;
    final digitos = [for (final d in cpf.split('')) int.parse(d)];
    for (final posicao in [9, 10]) {
      var soma = 0;
      for (var i = 0; i < posicao; i++) {
        soma += digitos[i] * (posicao + 1 - i);
      }
      if (soma * 10 % 11 % 10 != digitos[posicao]) return false;
    }
    return true;
  }

  static Validador area() => (final valor) {
        if ((valor ?? '').trim().isEmpty) return 'Informe a área em hectares.';
        final area = Formatos.lerNumero(valor!);
        if (area == null) return 'Use só números. Ex.: 50,5';
        return area <= 0 ? 'A área deve ser maior que zero.' : null;
      };
}
