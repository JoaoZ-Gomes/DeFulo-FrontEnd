import 'package:intl/intl.dart';

/// Formatação de datas e números em português, igual em todas as telas.
abstract final class Formatos {
  static const _local = 'pt_BR';

  /// 20/12/2026
  static String data(final DateTime valor) =>
      DateFormat('dd/MM/yyyy', _local).format(valor.toLocal());

  /// 20/12/2026 às 09:05
  static String dataHora(final DateTime valor) =>
      DateFormat("dd/MM/yyyy 'às' HH:mm", _local).format(valor.toLocal());

  /// 20 de dezembro
  static String diaPorExtenso(final DateTime valor) =>
      DateFormat("d 'de' MMMM", _local).format(valor);

  /// 50,5
  static String numero(final double valor) =>
      NumberFormat('#,##0.##', _local).format(valor);

  /// R$ 1.250,50
  static String dinheiro(final double valor) =>
      NumberFormat.currency(locale: _local, symbol: r'R$').format(valor);

  static String hectares(final double? valor) =>
      valor == null ? 'Não informada' : '${numero(valor)} ha';

  /// Número já preenchido em um campo, sem separador de milhar.
  static String? numeroParaCampo(final double? valor) =>
      valor == null ? null : NumberFormat('0.####', _local).format(valor);

  static final _comMilhar = RegExp(r'^[1-9]\d{0,2}(\.\d{3})+$');

  /// Lê "1.250,5", "1.250", "50,5", "50.5" ou "0.500"; devolve null se não for número.
  static double? lerNumero(final String texto) {
    final limpo = texto.trim();
    return double.tryParse(limpo.contains(',') || _comMilhar.hasMatch(limpo)
        ? limpo.replaceAll('.', '').replaceAll(',', '.')
        : limpo);
  }
}
