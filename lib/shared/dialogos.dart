import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Mostra um aviso curto no rodapé, no lugar do anterior.
void mostrarAviso(final BuildContext context, final String mensagem) =>
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));

/// Pede confirmação. Devolve `true` só se a pessoa confirmar.
Future<bool> confirmar(
  final BuildContext context, {
  required final String titulo,
  required final String mensagem,
  required final String acao,
  final bool destrutiva = false,
}) async {
  final confirmou = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: destrutiva
              ? TextButton.styleFrom(foregroundColor: context.cores.erro)
              : null,
          child: Text(acao),
        ),
      ],
    ),
  );
  return confirmou ?? false;
}

/// Abre uma lista rolável no rodapé e devolve o item escolhido.
Future<T?> escolherEmLista<T>(
  final BuildContext context, {
  required final String titulo,
  required final List<T> itens,
  required final IconData icone,
  required final String Function(T item) nome,
  required final String? Function(T item) detalhe,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppEspacos.xs),
            child: Text(titulo, style: context.textos.titleMedium),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: itens.length,
              itemBuilder: (context, i) {
                final complemento = detalhe(itens[i]);
                return ListTile(
                  leading: Icon(icone),
                  title: Text(nome(itens[i])),
                  subtitle: complemento == null || complemento.isEmpty
                      ? null
                      : Text(complemento),
                  onTap: () => Navigator.of(context).pop(itens[i]),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
