import 'dart:convert';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/inspecao/model/amostragem.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';

/// Leitura dos campos do laudo guardado no aparelho.
extension Laudo on InspecoesCampoLocalData {
  DateTime get data => DateTime.parse(createdAt).toLocal();

  NivelInfestacao get nivel => NivelInfestacao.fromString(nivelInfestacao);

  EstagioFenologico get estagio =>
      EstagioFenologico.fromString(estagioFenologico);

  /// Nomes completos, com o científico.
  List<String> get pragasDetectadas {
    try {
      return (jsonDecode(pragas) as List).cast<String>();
    } catch (_) {
      return const [];
    }
  }

  List<Amostragem> get contagens {
    final json = amostragens;
    if (json == null) return const [];
    return [
      for (final item in jsonDecode(json) as List)
        Amostragem.fromJson(item as Map<String, dynamic>),
    ];
  }

  /// Pelo grau que o engenheiro escolheu ou por uma contagem.
  bool get pedeControle =>
      nivel.exigeAcao || contagens.any((c) => c.atingiuControle);

  bool get temFoto => fotoPathLocal != null || fotoUrl != null;

  String? get coordenadas =>
      latitude == null || longitude == null ? null : '$latitude, $longitude';
}
