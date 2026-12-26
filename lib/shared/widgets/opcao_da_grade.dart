import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Uma opção da `GradeDeOpcoes`: emoji decorativo e nome.
class OpcaoDaGrade extends StatelessWidget {
  final String emoji;
  final String label;
  final bool marcada;
  final VoidCallback aoTocar;

  const OpcaoDaGrade({
    super.key,
    required this.emoji,
    required this.label,
    required this.marcada,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: marcada,
      child: Material(
        color: marcada
            ? Color.alphaBlend(cores.primaria.suave, cores.superficie)
            : cores.superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRaios.sm),
          side: BorderSide(
            color: marcada ? cores.primaria : cores.bordaCampo,
            width: marcada ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(AppEspacos.xs),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Text(emoji, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(height: AppEspacos.xxs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.textos.labelSmall!.copyWith(
                    color: marcada ? cores.primaria : cores.texto,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
