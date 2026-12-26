import 'package:defulo/shared/formatos.dart';
import 'package:flutter/material.dart';

/// Data escolhida no calendário. Mantém a hora de [valor].
class CampoDeData extends StatelessWidget {
  final String label;
  final DateTime valor;
  final ValueChanged<DateTime> aoMudar;

  const CampoDeData({
    super.key,
    required this.label,
    required this.valor,
    required this.aoMudar,
  });

  Future<void> _escolher(BuildContext context) async {
    final dia = await escolherDia(context, inicial: valor);
    if (dia != null) aoMudar(dia);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => _escolher(context),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(Formatos.data(valor)),
        ),
      ),
    );
  }
}

/// Abre o calendário e devolve o dia escolhido com a hora de [inicial].
Future<DateTime?> escolherDia(
  final BuildContext context, {
  required final DateTime inicial,
  final DateTime? ultimo,
  final String? pergunta,
}) async {
  final dia = await showDatePicker(
    context: context,
    initialDate: ultimo != null && inicial.isAfter(ultimo) ? ultimo : inicial,
    firstDate: DateTime(2000),
    lastDate: ultimo ?? DateTime(DateTime.now().year + 2, 12, 31),
    helpText: pergunta,
  );
  return dia == null
      ? null
      : DateTime(dia.year, dia.month, dia.day, inicial.hour, inicial.minute);
}
