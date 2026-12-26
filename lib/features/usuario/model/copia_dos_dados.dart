import 'dart:convert';

import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/usuario/model/conta.dart';

/// Texto (JSON) com o que o sistema guarda sobre a pessoa.
///
/// O produtor leva também fazendas, talhões, safras, eventos e laudos, que são dele. Os
/// demais perfis veem registros de outras pessoas, então levam só o cadastro.
Future<String> copiaDosDados(final Conta conta, final DeFuloDatabase db) async {
  final copia = <String, Object?>{
    'geradoEm': DateTime.now().toIso8601String(),
    'cadastro': {
      'nome': conta.nome,
      'email': conta.email,
      'telefone': conta.telefone,
      'cpf': conta.cpf,
      if (conta.ehEngenheiro) 'crea': conta.crea,
      'perfil': conta.perfilDescricao,
      'criadoEm': conta.criadaEm?.toIso8601String(),
    },
  };
  if (conta.perfil == 'PRODUTOR') {
    copia['fazendas'] = [
      for (final f in await db.select(db.fazendasLocal).get()) f.toJson(),
    ];
    copia['talhoes'] = [
      for (final t in await db.select(db.talhoesLocal).get()) t.toJson(),
    ];
    copia['safras'] = [
      for (final s in await db.select(db.safrasLocal).get()) s.toJson(),
    ];
    copia['eventos'] = [
      for (final e in await db.select(db.eventosManejosLocal).get()) e.toJson(),
    ];
    copia['laudos'] = [
      for (final i in await db.select(db.inspecoesCampoLocal).get()) i.toJson(),
    ];
  }
  return const JsonEncoder.withIndent('  ').convert(copia);
}
