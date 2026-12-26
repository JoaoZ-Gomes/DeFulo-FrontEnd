import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:flutter_test/flutter_test.dart';

EventoLocal aplicacao(
  DateTime data,
  Map<String, int> carencias, {
  String status = 'EXECUTADO',
  String tipo = 'PULVERIZACAO',
}) =>
    EventoLocal(
      talhaoId: 1,
      tipo: tipo,
      dataEvento: data,
      status: status,
      dados: {
        'aplicacao': Aplicacao(produtos: [
          for (final MapEntry(key: nome, value: dias) in carencias.entries)
            ProdutoAplicado(
                nome: nome, dose: 1, unidade: 'L/ha', carenciaDias: dias),
        ]).toJson(),
      },
      createdAt: data,
      updatedAt: data,
    );

void main() {
  final dia1 = DateTime(2026, 3, 1, 17, 30);

  test('libera no dia certo, sem depender da hora da aplicação', () {
    final eventos = [
      aplicacao(dia1, const {'A': 30})
    ];
    expect(Carencia.em(DateTime(2026, 3, 30, 23), eventos)!.liberadaEm,
        DateTime(2026, 3, 31));
    expect(Carencia.em(DateTime(2026, 3, 31, 6), eventos), isNull);
  });

  test('vale a que termina por último, na mistura e entre aplicações', () {
    final eventos = [
      aplicacao(dia1, const {'A': 7, 'B': 21}),
      aplicacao(DateTime(2026, 3, 10), const {'C': 3}),
    ];
    final carencia = Carencia.em(DateTime(2026, 3, 11), eventos)!;
    expect(carencia.produto, 'B');
    expect(carencia.liberadaEm, DateTime(2026, 3, 22));
  });

  test('aplicação posterior, cancelada ou sem carência não impede', () {
    expect(
        Carencia.em(DateTime(2026, 2, 28), [
          aplicacao(dia1, const {'A': 30})
        ]),
        isNull);
    expect(
        Carencia.em(dia1, [
          aplicacao(dia1, const {'A': 30}, status: 'CANCELADO'),
          aplicacao(dia1, const {'A': 0}),
          aplicacao(dia1, const {'A': 30}, tipo: 'CAPINA'),
        ]),
        isNull);
  });

  test('aplicação que não foi marcada como executada também avisa', () {
    expect(
        Carencia.em(dia1, [
          aplicacao(dia1, const {'A': 30}, status: 'PENDENTE')
        ]),
        isNotNull);
  });
}
