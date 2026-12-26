import 'dart:convert';

import 'package:defulo/core/database/database.dart';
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

  bool get temFoto => fotoPathLocal != null || fotoUrl != null;

  String? get coordenadas =>
      latitude == null || longitude == null ? null : '$latitude, $longitude';
}
