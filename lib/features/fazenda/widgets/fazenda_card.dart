import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/icone_em_caixa.dart';
import 'package:flutter/material.dart';

/// Fazenda na lista. As ações nulas não aparecem.
class FazendaCard extends StatelessWidget {
  final FazendaLocal fazenda;
  final VoidCallback aoAbrir;
  final VoidCallback aoVerTalhoes;
  final VoidCallback? aoEditar;
  final VoidCallback? aoExcluir;

  const FazendaCard({
    super.key,
    required this.fazenda,
    required this.aoAbrir,
    required this.aoVerTalhoes,
    this.aoEditar,
    this.aoExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return DeFuloCard(
      onTap: aoAbrir,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconeEmCaixa(
                icone: Icons.location_city,
                cor: context.cores.primaria,
                tamanho: 48,
              ),
              const SizedBox(width: AppEspacos.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fazenda.nome, style: context.textos.titleMedium),
                    Text(
                      fazenda.localizacao ?? 'Local não informado',
                      style: context.textos.bodySmall,
                    ),
                  ],
                ),
              ),
              if (aoExcluir != null)
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Mais opções de ${fazenda.nome}',
                  onSelected: (acao) => acao(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: aoExcluir,
                      child: Text(
                        'Excluir fazenda',
                        style: TextStyle(color: context.cores.erro),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: AppEspacos.sm),
          Text(
            'Área: ${Formatos.hectares(fazenda.areaTotal)}\n'
            'Produtor: ${fazenda.produtorNome ?? 'Não informado'}',
            style: context.textos.bodyMedium,
          ),
          const SizedBox(height: AppEspacos.sm),
          Row(
            children: [
              if (aoEditar != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: aoEditar,
                    child: const Text('Editar'),
                  ),
                ),
                const SizedBox(width: AppEspacos.xs),
              ],
              Expanded(
                child: OutlinedButton(
                  onPressed: aoVerTalhoes,
                  child: const Text('Talhões'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
