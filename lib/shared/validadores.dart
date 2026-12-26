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

  static Validador positivo({required final bool obrigatorio}) =>
      (final valor) {
        if ((valor ?? '').trim().isEmpty) {
          return obrigatorio ? 'Informe o valor.' : null;
        }
        final numero = Formatos.lerNumero(valor!);
        if (numero == null) return 'Use só números. Ex.: 0,5';
        return numero <= 0 ? 'Deve ser maior que zero.' : null;
      };

  static Validador naoNegativo({required final bool obrigatorio}) =>
      (final valor) {
        if ((valor ?? '').trim().isEmpty) {
          return obrigatorio ? 'Informe o valor.' : null;
        }
        final numero = Formatos.lerNumero(valor!);
        if (numero == null) return 'Use só números. Ex.: 1250,50';
        return numero < 0 ? 'Não pode ser negativo.' : null;
      };

  /// Contagem em campo: zero é um resultado válido.
  static Validador contagem() => (final valor) {
        final numero = Formatos.lerNumero(valor ?? '');
        return numero == null || numero < 0 ? 'Informe' : null;
      };

  static Validador carencia() => (final valor) {
        final dias = int.tryParse((valor ?? '').trim());
        return dias == null || dias < 0 || dias > 365
            ? 'Informe de 0 a 365 dias.'
            : null;
      };

  static Validador area() => (final valor) {
        if ((valor ?? '').trim().isEmpty) return 'Informe a área em hectares.';
        final area = Formatos.lerNumero(valor!);
        if (area == null) return 'Use só números. Ex.: 50,5';
        return area <= 0 ? 'A área deve ser maior que zero.' : null;
      };
}
