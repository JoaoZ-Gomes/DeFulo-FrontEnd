import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:flutter/material.dart';

/// Campo de senha com o botão de mostrar e ocultar.
class CampoDeSenha extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? Function(String?) validator;
  final Iterable<String> autofillHints;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  const CampoDeSenha({
    super.key,
    this.label = 'Senha',
    required this.controller,
    required this.validator,
    required this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  State<CampoDeSenha> createState() => _CampoDeSenhaState();
}

class _CampoDeSenhaState extends State<CampoDeSenha> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return DeFuloTextInput(
      label: widget.label,
      controller: widget.controller,
      prefixIcon: Icons.lock_outline_rounded,
      obscureText: _oculta,
      textCapitalization: TextCapitalization.none,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      enabled: widget.enabled,
      maxLength: 72,
      onSubmitted: widget.onSubmitted,
      validator: widget.validator,
      suffixIcon: IconButton(
        icon: Icon(_oculta
            ? Icons.visibility_outlined
            : Icons.visibility_off_outlined),
        tooltip: _oculta ? 'Mostrar senha' : 'Ocultar senha',
        onPressed: () => setState(() => _oculta = !_oculta),
      ),
    );
  }
}
