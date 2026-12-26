import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/usuario/model/conta.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/info_tile.dart';
import 'package:defulo/shared/widgets/status_badge.dart';
import 'package:flutter/material.dart';

/// Uma conta na lista do administrador, com as ações que cabem a ela.
class ContaCard extends StatelessWidget {
  final Conta conta;

  /// Nome do talhão vinculado, só para RTV.
  final String? talhao;

  /// Há uma alteração desta conta em andamento.
  final bool ocupada;
  final VoidCallback aoAprovar;
  final VoidCallback aoRecusar;
  final VoidCallback aoVincular;

  const ContaCard({
    super.key,
    required this.conta,
    this.talhao,
    required this.ocupada,
    required this.aoAprovar,
    required this.aoRecusar,
    required this.aoVincular,
  });

  @override
  Widget build(BuildContext context) {
    final telefone = conta.telefone ?? '';
    return DeFuloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(conta.nome, style: context.textos.titleSmall),
              ),
              if (conta.pendente)
                StatusBadge(label: 'Aguardando', cor: context.cores.aviso),
            ],
          ),
          Text(conta.perfilDescricao, style: context.textos.bodySmall),
          const SizedBox(height: AppEspacos.sm),
          InfoTile(
            label: 'E-mail',
            value: conta.email,
            icon: Icons.email_outlined,
          ),
          if (telefone.isNotEmpty) ...[
            const SizedBox(height: AppEspacos.xs),
            InfoTile(
              label: 'Telefone',
              value: telefone,
              icon: Icons.phone_outlined,
            ),
          ],
          if (conta.ehRtv) ...[
            const SizedBox(height: AppEspacos.xs),
            InfoTile(
              label: 'Talhão que acompanha',
              value: talhao ?? 'Nenhum',
              icon: Icons.grid_on,
            ),
          ],
          if (conta.pendente) ...[
            const SizedBox(height: AppEspacos.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: context.cores.erro,
                      side: BorderSide(color: context.cores.erro, width: 1.5),
                    ),
                    onPressed: ocupada ? null : aoRecusar,
                    child: const Text('Recusar'),
                  ),
                ),
                const SizedBox(width: AppEspacos.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: ocupada ? null : aoAprovar,
                    child: const Text('Aprovar'),
                  ),
                ),
              ],
            ),
          ] else if (conta.ehRtv) ...[
            const SizedBox(height: AppEspacos.sm),
            OutlinedButton(
              onPressed: ocupada ? null : aoVincular,
              child: Text(
                  conta.talhaoId == null ? 'Vincular talhão' : 'Trocar talhão'),
            ),
          ],
        ],
      ),
    );
  }
}
