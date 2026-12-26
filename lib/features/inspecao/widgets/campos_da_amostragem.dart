import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/inspecao/model/amostragem.dart';
import 'package:defulo/features/inspecao/model/inspecao_model.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:flutter/material.dart';

/// Preenchimento da [Amostragem] de uma praga, para usar dentro de um [Form].
class AmostragemController extends ChangeNotifier {
  static const maximoDePontos = 100;

  final String praga;
  final _unidade = TextEditingController();
  final _nivel = TextEditingController();
  final _pontos = <TextEditingController>[];

  AmostragemController(this.praga) {
    _unidade.addListener(notifyListeners);
    _nivel.addListener(notifyListeners);
    adicionarPonto();
  }

  void adicionarPonto() {
    _pontos.add(TextEditingController()..addListener(notifyListeners));
    notifyListeners();
  }

  void removerUltimoPonto() {
    final ponto = _pontos.removeLast();
    notifyListeners();
    // O campo ainda usa o texto até a tela se redesenhar.
    WidgetsBinding.instance.addPostFrameCallback((_) => ponto.dispose());
  }

  /// A amostragem, ou null enquanto faltar algum campo.
  Amostragem? get valor {
    final contagens = [
      for (final ponto in _pontos) Formatos.lerNumero(ponto.text),
    ];
    final nivel = Formatos.lerNumero(_nivel.text);
    final unidade = _unidade.text.trim();
    if (unidade.isEmpty ||
        nivel == null ||
        nivel <= 0 ||
        contagens.any((valor) => valor == null || valor < 0)) {
      return null;
    }
    return Amostragem(
      praga: praga,
      unidade: unidade,
      contagens: contagens.nonNulls.toList(),
      nivelDeControle: nivel,
    );
  }

  @override
  void dispose() {
    _unidade.dispose();
    _nivel.dispose();
    for (final ponto in _pontos) {
      ponto.dispose();
    }
    super.dispose();
  }
}

/// Contagem por ponto de uma praga, com a média calculada na hora.
class CamposDaAmostragem extends StatelessWidget {
  static const _numerico = TextInputType.numberWithOptions(decimal: true);

  final AmostragemController controller;
  final VoidCallback aoRemover;

  const CamposDaAmostragem({
    super.key,
    required this.controller,
    required this.aoRemover,
  });

  @override
  Widget build(BuildContext context) {
    final nome = PragasComuns.nomePopular(controller.praga);
    final larguraDoPonto = MediaQuery.textScalerOf(context).scale(96);

    return DeFuloCard(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final pontos = controller._pontos;
          final amostragem = controller.valor;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(nome, style: context.textos.titleSmall),
                  ),
                  IconButton(
                    tooltip: 'Remover a contagem de $nome',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: aoRemover,
                  ),
                ],
              ),
              const SizedBox(height: AppEspacos.xs),
              DeFuloTextInput(
                label: 'O que você contou',
                hint: 'Ex.: lagartas por metro',
                controller: controller._unidade,
                textCapitalization: TextCapitalization.none,
                maxLength: 60,
                validator: Validadores.obrigatorio('Informe o que contou.'),
              ),
              const SizedBox(height: AppEspacos.sm),
              DeFuloTextInput(
                label: 'Nível de controle',
                hint: 'Média que indica o controle',
                controller: controller._nivel,
                keyboardType: _numerico,
                validator: Validadores.positivo(obrigatorio: true),
              ),
              const SizedBox(height: AppEspacos.sm),
              Wrap(
                spacing: AppEspacos.xs,
                runSpacing: AppEspacos.sm,
                children: [
                  for (final (i, ponto) in pontos.indexed)
                    SizedBox(
                      key: ObjectKey(ponto),
                      width: larguraDoPonto,
                      child: DeFuloTextInput(
                        label: 'Ponto ${i + 1}',
                        controller: ponto,
                        keyboardType: _numerico,
                        validator: Validadores.contagem(),
                      ),
                    ),
                ],
              ),
              Wrap(
                children: [
                  if (pontos.length < AmostragemController.maximoDePontos)
                    TextButton.icon(
                      onPressed: controller.adicionarPonto,
                      icon: const Icon(Icons.add),
                      label: const Text('Adicionar ponto'),
                    ),
                  if (pontos.length > 1)
                    TextButton.icon(
                      onPressed: controller.removerUltimoPonto,
                      icon: const Icon(Icons.remove),
                      label: const Text('Remover último'),
                    ),
                ],
              ),
              if (amostragem != null) ...[
                const SizedBox(height: AppEspacos.xs),
                ResultadoDaAmostragem(amostragem),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Média da contagem comparada com o nível de controle.
class ResultadoDaAmostragem extends StatelessWidget {
  final Amostragem amostragem;

  const ResultadoDaAmostragem(this.amostragem, {super.key});

  @override
  Widget build(BuildContext context) {
    final atingiu = amostragem.atingiuControle;
    return AvisoEmCaixa(
      texto: amostragem.resumo,
      icone: atingiu ? Icons.warning_amber_rounded : Icons.check_circle_outline,
      cor: atingiu ? context.cores.erro : context.cores.sucesso,
    );
  }
}
