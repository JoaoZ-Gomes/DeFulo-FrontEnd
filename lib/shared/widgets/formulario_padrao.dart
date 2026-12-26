import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/botao_de_salvar.dart';
import 'package:defulo/shared/widgets/conteudo_limitado.dart';
import 'package:flutter/material.dart';

/// Estrutura das telas de cadastro: campos espaçados, largura limitada e os
/// botões Cancelar e Salvar no fim.
class FormularioPadrao extends StatelessWidget {
  final String titulo;
  final String? contexto;
  final GlobalKey<FormState> formKey;
  final List<Widget> campos;
  final String rotuloDeSalvar;
  final bool salvando;
  final VoidCallback aoSalvar;

  const FormularioPadrao({
    super.key,
    required this.titulo,
    this.contexto,
    required this.formKey,
    required this.campos,
    required this.rotuloDeSalvar,
    required this.salvando,
    required this.aoSalvar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppEspacos.md),
          child: ConteudoLimitado(
            largura: AppLarguras.formulario,
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (contexto != null) ...[
                    Text(
                      contexto!,
                      style: context.textos.bodyMedium!
                          .copyWith(color: context.cores.textoSuave),
                    ),
                    const SizedBox(height: AppEspacos.md),
                  ],
                  for (final campo in campos) ...[
                    campo,
                    const SizedBox(height: AppEspacos.md),
                  ],
                  const SizedBox(height: AppEspacos.xs),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: salvando
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: AppEspacos.sm),
                      Expanded(
                        child: BotaoDeSalvar(
                          rotulo: rotuloDeSalvar,
                          salvando: salvando,
                          aoSalvar: aoSalvar,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
