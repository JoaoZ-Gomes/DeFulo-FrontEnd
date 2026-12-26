import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:defulo/features/evento/providers/evento_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Avisa se o talhão estava em carência no [dia] da colheita. Devolve `true` se
/// estiver liberado ou se a pessoa quiser registrar mesmo assim.
Future<bool> confirmarColheita(
  final BuildContext context,
  final WidgetRef ref, {
  required final int talhaoId,
  required final DateTime dia,
}) async {
  final repo = await ref.read(eventoRepositoryProvider.future);
  final carencia = Carencia.em(dia, await repo.listarPorTalhao(talhaoId));
  if (carencia == null) return true;
  if (!context.mounted) return false;
  return confirmar(
    context,
    titulo: 'Talhão em carência',
    mensagem: 'Pela carência de ${carencia.produto}, a colheita só é liberada '
        'em ${Formatos.data(carencia.liberadaEm)}. Registrar mesmo assim?',
    acao: 'Registrar',
    destrutiva: true,
  );
}
