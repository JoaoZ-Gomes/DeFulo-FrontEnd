import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Topo do perfil com o nome e o papel da pessoa.
class PerfilCabecalho extends StatelessWidget {
  final String nome;
  final String papel;

  const PerfilCabecalho({super.key, required this.nome, required this.papel});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppEspacos.lg),
      decoration: const BoxDecoration(gradient: AppMarca.gradiente),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: AppMarca.sobreMarca,
            child: Icon(Icons.person, size: 48, color: AppMarca.verde),
          ),
          const SizedBox(height: AppEspacos.sm),
          Text(
            nome,
            textAlign: TextAlign.center,
            style:
                context.textos.titleLarge!.copyWith(color: AppMarca.sobreMarca),
          ),
          Text(
            papel,
            style: context.textos.bodyMedium!
                .copyWith(color: AppMarca.sobreMarcaSuave),
          ),
        ],
      ),
    );
  }
}
