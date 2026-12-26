import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  test('datas e números saem no formato brasileiro', () {
    final data = DateTime(2026, 12, 5, 8, 3);
    expect(Formatos.data(data), '05/12/2026');
    expect(Formatos.dataHora(data), contains('08:03'));
    expect(Formatos.diaPorExtenso(data), contains('dezembro'));
    expect(Formatos.hectares(1250.5), contains('1.250,5'));
  });

  test('lê número com vírgula, ponto decimal ou ponto de milhar', () {
    expect(Formatos.lerNumero('50,5'), 50.5);
    expect(Formatos.lerNumero('50.5'), 50.5);
    expect(Formatos.lerNumero('1.250'), 1250);
    expect(Formatos.lerNumero(' 1.250,75 '), 1250.75);
    expect(Formatos.lerNumero('dez'), isNull);
  });

  test('o número preenchido no campo volta igual', () {
    for (final valor in [150.0, 50.5, 1250.0, 0.125]) {
      expect(Formatos.lerNumero(Formatos.numeroParaCampo(valor)!), valor);
    }
    expect(Formatos.numeroParaCampo(null), isNull);
  });

  test('validadores recusam o que o servidor recusaria', () {
    final area = Validadores.area();
    expect(area(''), isNotNull);
    expect(area('0'), isNotNull);
    expect(area('-3'), isNotNull);
    expect(area('abc'), isNotNull);
    expect(area('12,5'), isNull);

    expect(Validadores.obrigatorio('falta')('  '), 'falta');
    expect(Validadores.obrigatorio('falta')('ok'), isNull);
    expect(Validadores.minimo(3, 'curto')(' ab '), 'curto');
    expect(Validadores.minimo(3, 'curto')('abc'), isNull);
  });

  test('CPF é opcional, mas precisa ser válido', () {
    final cpf = Validadores.cpf();
    expect(cpf(''), isNull);
    expect(cpf('529.982.247-25'), isNull);
    expect(cpf('52998224725'), isNull);
    for (final errado in ['529.982.247-24', '111.111.111-11', '123', 'abc']) {
      expect(cpf(errado), isNotNull, reason: errado);
    }
  });

  test('e-mail precisa de nome, arroba e domínio', () {
    final email = Validadores.email();
    expect(email(' ana@teste.com '), isNull);
    for (final errado in ['', 'ana', 'ana@teste', 'a na@teste.com']) {
      expect(email(errado), isNotNull, reason: errado);
    }
  });
}
