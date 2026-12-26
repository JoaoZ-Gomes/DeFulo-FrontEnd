import 'package:defulo/features/evento/model/evento_repository.dart';

/// Produto de uma aplicação, com a dose e a carência da bula.
class ProdutoAplicado {
  static const unidades = [
    'L/ha',
    'mL/ha',
    'kg/ha',
    'g/ha',
    'mL/100 L',
    'g/100 L'
  ];

  final String nome;
  final double dose;
  final String unidade;

  /// Dias entre a aplicação e a colheita.
  final int carenciaDias;

  const ProdutoAplicado({
    required this.nome,
    required this.dose,
    required this.unidade,
    required this.carenciaDias,
  });

  factory ProdutoAplicado.fromJson(Map<String, dynamic> json) =>
      ProdutoAplicado(
        nome: json['nome'] as String,
        dose: (json['dose'] as num).toDouble(),
        unidade: json['unidade'] as String,
        carenciaDias: json['carenciaDias'] as int,
      );

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'dose': dose,
        'unidade': unidade,
        'carenciaDias': carenciaDias,
      };
}

/// O que foi aplicado em uma pulverização. A mistura pode ter vários produtos.
class Aplicacao {
  final List<ProdutoAplicado> produtos;
  final String? alvo;
  final double? areaHa;

  /// Em litros por hectare.
  final double? volumeCalda;

  const Aplicacao({
    required this.produtos,
    this.alvo,
    this.areaHa,
    this.volumeCalda,
  });

  factory Aplicacao.fromJson(Map<String, dynamic> json) => Aplicacao(
        produtos: [
          for (final produto in json['produtos'] as List)
            ProdutoAplicado.fromJson(produto as Map<String, dynamic>),
        ],
        alvo: json['alvo'] as String?,
        areaHa: (json['areaHa'] as num?)?.toDouble(),
        volumeCalda: (json['volumeCalda'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'produtos': [for (final produto in produtos) produto.toJson()],
        'alvo': alvo,
        'areaHa': areaHa,
        'volumeCalda': volumeCalda,
      };
}

/// Produto que impede a colheita até o dia [liberadaEm].
class Carencia {
  final String produto;
  final DateTime liberadaEm;

  const Carencia({required this.produto, required this.liberadaEm});

  /// A carência que termina por último entre as que impedem colher no [dia], ou
  /// null se a colheita estiver liberada.
  ///
  /// Conta também a aplicação ainda não marcada como executada: na dúvida, é
  /// mais seguro avisar.
  static Carencia? em(DateTime dia, Iterable<EventoLocal> eventos) {
    final colheita = _soData(dia);
    Carencia? ultima;
    for (final evento in eventos) {
      final aplicada = _soData(evento.dataEvento);
      if (evento.status == 'CANCELADO' || aplicada.isAfter(colheita)) continue;
      for (final produto
          in evento.aplicacao?.produtos ?? const <ProdutoAplicado>[]) {
        final liberada = DateTime(
            aplicada.year, aplicada.month, aplicada.day + produto.carenciaDias);
        if (!liberada.isAfter(colheita)) continue;
        if (ultima == null || liberada.isAfter(ultima.liberadaEm)) {
          ultima = Carencia(produto: produto.nome, liberadaEm: liberada);
        }
      }
    }
    return ultima;
  }

  static DateTime _soData(DateTime valor) {
    final local = valor.toLocal();
    return DateTime(local.year, local.month, local.day);
  }
}
