import 'package:defulo/shared/formatos.dart';

/// Contagem de uma praga nos pontos avaliados do talhão.
class Amostragem {
  final String praga;

  /// O que foi contado. Ex.: "lagartas por metro".
  final String unidade;

  /// Valor de cada ponto, na ordem em que foi avaliado.
  final List<double> contagens;

  /// Média a partir da qual o engenheiro indica o controle. Muda com a praga e
  /// a cultura, por isso ele define em cada laudo.
  final double nivelDeControle;

  const Amostragem({
    required this.praga,
    required this.unidade,
    required this.contagens,
    required this.nivelDeControle,
  });

  factory Amostragem.fromJson(Map<String, dynamic> json) => Amostragem(
        praga: json['praga'] as String,
        unidade: json['unidade'] as String,
        contagens: [
          for (final valor in json['contagens'] as List)
            (valor as num).toDouble(),
        ],
        nivelDeControle: (json['nivelDeControle'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'praga': praga,
        'unidade': unidade,
        'contagens': contagens,
        'nivelDeControle': nivelDeControle,
      };

  double get media => contagens.reduce((a, b) => a + b) / contagens.length;

  bool get atingiuControle => media >= nivelDeControle;

  /// Ex.: "Média de 2,5 lagartas por metro em 4 pontos. Nível de controle: 2,
  /// atingido."
  String get resumo {
    final pontos =
        contagens.length == 1 ? '1 ponto' : '${contagens.length} pontos';
    return 'Média de ${Formatos.numero(media)} $unidade em $pontos. '
        'Nível de controle: ${Formatos.numero(nivelDeControle)}, '
        '${atingiuControle ? 'atingido' : 'não atingido'}.';
  }
}
