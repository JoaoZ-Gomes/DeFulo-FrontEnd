import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/model/aplicacao.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/defulo_card.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/titulo_de_secao.dart';
import 'package:flutter/material.dart';

/// Textos de um produto enquanto a pessoa preenche.
class _ProdutoEmEdicao {
  final TextEditingController nome;
  final TextEditingController dose;
  final TextEditingController carencia;
  String unidade;

  _ProdutoEmEdicao([ProdutoAplicado? produto])
      : nome = TextEditingController(text: produto?.nome),
        dose = TextEditingController(
            text: Formatos.numeroParaCampo(produto?.dose)),
        carencia =
            TextEditingController(text: produto?.carenciaDias.toString()),
        unidade = produto?.unidade ?? ProdutoAplicado.unidades.first;

  void dispose() {
    nome.dispose();
    dose.dispose();
    carencia.dispose();
  }
}

/// Preenchimento de uma [Aplicacao], para usar dentro de um [Form].
class AplicacaoController extends ChangeNotifier {
  final List<_ProdutoEmEdicao> _produtos;
  final TextEditingController _alvo;
  final TextEditingController _area;
  final TextEditingController _calda;

  AplicacaoController(Aplicacao? aplicacao, {double? areaDoTalhao})
      : _produtos = [
          for (final produto in aplicacao?.produtos ?? <ProdutoAplicado>[])
            _ProdutoEmEdicao(produto),
          if (aplicacao == null) _ProdutoEmEdicao(),
        ],
        _alvo = TextEditingController(text: aplicacao?.alvo),
        _area = TextEditingController(
            text: Formatos.numeroParaCampo(
                aplicacao == null ? areaDoTalhao : aplicacao.areaHa)),
        _calda = TextEditingController(
            text: Formatos.numeroParaCampo(aplicacao?.volumeCalda));

  /// Só chame depois de validar o formulário.
  Aplicacao get valor => Aplicacao(
        produtos: [
          for (final p in _produtos)
            ProdutoAplicado(
              nome: p.nome.text.trim(),
              dose: Formatos.lerNumero(p.dose.text)!,
              unidade: p.unidade,
              carenciaDias: int.parse(p.carencia.text.trim()),
            ),
        ],
        alvo: _alvo.text.trim().isEmpty ? null : _alvo.text.trim(),
        areaHa: Formatos.lerNumero(_area.text),
        volumeCalda: Formatos.lerNumero(_calda.text),
      );

  void _adicionar() {
    _produtos.add(_ProdutoEmEdicao());
    notifyListeners();
  }

  void _remover(_ProdutoEmEdicao produto) {
    _produtos.remove(produto);
    notifyListeners();
    // Os campos ainda usam os textos até a tela se redesenhar.
    WidgetsBinding.instance.addPostFrameCallback((_) => produto.dispose());
  }

  @override
  void dispose() {
    for (final produto in _produtos) {
      produto.dispose();
    }
    _alvo.dispose();
    _area.dispose();
    _calda.dispose();
    super.dispose();
  }
}

/// Produtos, alvo, área e calda de uma pulverização.
class CamposDaAplicacao extends StatelessWidget {
  static const _maximo = 10;
  static const _numerico = TextInputType.numberWithOptions(decimal: true);

  final AplicacaoController controller;

  const CamposDaAplicacao({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TituloDeSecao('Produtos aplicados'),
          for (final (i, produto) in controller._produtos.indexed) ...[
            _CamposDoProduto(
              key: ObjectKey(produto),
              numero: i + 1,
              produto: produto,
              aoRemover: controller._produtos.length == 1
                  ? null
                  : () => controller._remover(produto),
            ),
            const SizedBox(height: AppEspacos.sm),
          ],
          if (controller._produtos.length < _maximo)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: controller._adicionar,
                icon: const Icon(Icons.add),
                label: const Text('Adicionar produto da mistura'),
              ),
            ),
          const SizedBox(height: AppEspacos.sm),
          DeFuloTextInput(
            label: 'Alvo: praga, doença ou planta daninha (opcional)',
            hint: 'Ex.: Ferrugem asiática',
            controller: controller._alvo,
            prefixIcon: Icons.bug_report_outlined,
            maxLength: 200,
          ),
          const SizedBox(height: AppEspacos.md),
          DeFuloTextInput(
            label: 'Área aplicada em ha (opcional)',
            controller: controller._area,
            prefixIcon: Icons.square_foot,
            keyboardType: _numerico,
            validator: Validadores.positivo(obrigatorio: false),
          ),
          const SizedBox(height: AppEspacos.md),
          DeFuloTextInput(
            label: 'Volume de calda em L/ha (opcional)',
            controller: controller._calda,
            prefixIcon: Icons.water_drop_outlined,
            keyboardType: _numerico,
            validator: Validadores.positivo(obrigatorio: false),
          ),
        ],
      ),
    );
  }
}

class _CamposDoProduto extends StatelessWidget {
  final int numero;
  final _ProdutoEmEdicao produto;
  final VoidCallback? aoRemover;

  const _CamposDoProduto({
    super.key,
    required this.numero,
    required this.produto,
    required this.aoRemover,
  });

  @override
  Widget build(BuildContext context) {
    // Uma unidade de outra versão do app continua podendo ser escolhida.
    final unidades = {...ProdutoAplicado.unidades, produto.unidade};
    return DeFuloCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child:
                    Text('Produto $numero', style: context.textos.titleSmall),
              ),
              if (aoRemover != null)
                IconButton(
                  tooltip: 'Remover produto $numero',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: aoRemover,
                ),
            ],
          ),
          const SizedBox(height: AppEspacos.xs),
          DeFuloTextInput(
            label: 'Nome comercial',
            controller: produto.nome,
            maxLength: 150,
            textCapitalization: TextCapitalization.words,
            validator: Validadores.obrigatorio('Informe o produto.'),
          ),
          const SizedBox(height: AppEspacos.sm),
          DeFuloTextInput(
            label: 'Dose',
            hint: 'Ex.: 0,5',
            controller: produto.dose,
            keyboardType: CamposDaAplicacao._numerico,
            validator: Validadores.positivo(obrigatorio: true),
          ),
          const SizedBox(height: AppEspacos.sm),
          DropdownButtonFormField<String>(
            initialValue: produto.unidade,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Unidade da dose'),
            items: [
              for (final unidade in unidades)
                DropdownMenuItem(value: unidade, child: Text(unidade)),
            ],
            onChanged: (unidade) => produto.unidade = unidade!,
          ),
          const SizedBox(height: AppEspacos.sm),
          DeFuloTextInput(
            label: 'Carência em dias (veja a bula)',
            hint: 'Ex.: 30',
            controller: produto.carencia,
            keyboardType: TextInputType.number,
            validator: Validadores.carencia(),
          ),
        ],
      ),
    );
  }
}
