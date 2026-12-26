import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/shared/widgets/icone_em_caixa.dart';
import 'package:flutter/material.dart';

/// Base das telas vazia, de erro e sem permissão. Rola se não couber.
class MensagemDeEstado extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String titulo;
  final String mensagem;
  final String? rotuloDaAcao;
  final VoidCallback? aoAgir;

  const MensagemDeEstado({
    super.key,
    required this.icone,
    required this.cor,
    required this.titulo,
    required this.mensagem,
    this.rotuloDaAcao,
    this.aoAgir,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppEspacos.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconeEmCaixa(icone: icone, cor: cor, tamanho: 80),
              const SizedBox(height: AppEspacos.lg),
              Text(
                titulo,
                style: context.textos.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppEspacos.xs),
              Text(
                mensagem,
                style: context.textos.bodyMedium!
                    .copyWith(color: context.cores.textoSuave),
                textAlign: TextAlign.center,
              ),
              if (aoAgir != null && rotuloDaAcao != null) ...[
                const SizedBox(height: AppEspacos.lg),
                FilledButton(onPressed: aoAgir, child: Text(rotuloDaAcao!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
