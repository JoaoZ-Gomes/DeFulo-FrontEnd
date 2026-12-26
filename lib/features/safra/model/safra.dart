import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/evento/model/evento_repository.dart';
import 'package:defulo/shared/formatos.dart';

/// Ciclo de uma cultura no talhão. Fica aberta até a pessoa encerrar.
class SafraLocal {
  static const kgPorSaca = 60.0;

  final int? id;
  final int talhaoId;
  final String cultura;
  final String? cultivar;
  final DateTime dataPlantio;

  /// Área plantada nesta safra; a do talhão pode mudar depois.
  final double areaHa;

  /// Null enquanto a safra está aberta.
  final DateTime? encerradaEm;

  /// Total colhido, informado ao encerrar.
  final double? producaoKg;

  const SafraLocal({
    this.id,
    required this.talhaoId,
    required this.cultura,
    this.cultivar,
    required this.dataPlantio,
    required this.areaHa,
    this.encerradaEm,
    this.producaoKg,
  });

  factory SafraLocal.fromRow(SafrasLocalData linha) => SafraLocal(
        id: linha.id,
        talhaoId: linha.talhaoId,
        cultura: linha.cultura,
        cultivar: linha.cultivar,
        dataPlantio: DateTime.parse(linha.dataPlantio),
        areaHa: linha.areaHa,
        encerradaEm: linha.encerradaEm == null
            ? null
            : DateTime.parse(linha.encerradaEm!),
        producaoKg: linha.producaoKg,
      );

  bool get aberta => encerradaEm == null;

  /// Ex.: "Soja, plantio em 20/10/2026".
  String get nome => '$cultura, plantio em ${Formatos.data(dataPlantio)}';

  /// Ex.: "Soja (BMX Potência)".
  String get culturaComCultivar =>
      cultivar == null ? cultura : '$cultura ($cultivar)';

  /// Sacas de 60 kg por hectare, ou null se a safra está aberta.
  double? get produtividade =>
      producaoKg == null ? null : producaoKg! / kgPorSaca / areaHa;

  /// A mesma safra encerrada ou, sem [em], aberta de novo.
  SafraLocal comEncerramento({DateTime? em, double? producaoKg}) => SafraLocal(
        id: id,
        talhaoId: talhaoId,
        cultura: cultura,
        cultivar: cultivar,
        dataPlantio: dataPlantio,
        areaHa: areaHa,
        encerradaEm: em,
        producaoKg: producaoKg,
      );

  /// Gasto com os [eventos] já executados. O planejado ainda não foi gasto.
  static double custoDe(Iterable<EventoLocal> eventos) => eventos
      .where((evento) => evento.executado)
      .fold(0, (total, evento) => total + (evento.custo ?? 0));
}
