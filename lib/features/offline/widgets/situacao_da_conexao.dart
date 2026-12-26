import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Topo do Status do Campo: diz se há conexão e o que isso muda.
class SituacaoDaConexao extends StatelessWidget {
  final bool conectado;

  const SituacaoDaConexao({super.key, required this.conectado});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppMarca.campo,
      padding: const EdgeInsets.all(AppEspacos.lg),
      child: Column(
        children: [
          Icon(
            conectado ? Icons.wifi_rounded : Icons.agriculture_rounded,
            size: 56,
            color: conectado ? AppMarca.sobreMarcaSuave : AppMarca.ambar,
          ),
          const SizedBox(height: AppEspacos.sm),
          Text(
            conectado ? 'Conectado' : 'Modo Campo: sem conexão',
            textAlign: TextAlign.center,
            style: context.textos.headlineSmall!
                .copyWith(color: AppMarca.sobreMarca),
          ),
          const SizedBox(height: AppEspacos.xxs),
          Text(
            conectado
                ? 'As alterações são enviadas automaticamente.'
                : 'Continue registrando normalmente. Tudo fica salvo no '
                    'aparelho e é enviado quando a internet voltar.',
            textAlign: TextAlign.center,
            style: context.textos.bodyMedium!
                .copyWith(color: AppMarca.sobreMarcaSuave),
          ),
        ],
      ),
    );
  }
}
