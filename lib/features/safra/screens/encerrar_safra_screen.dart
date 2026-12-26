import 'package:defulo/core/theme/app_tokens.dart';
import 'package:defulo/features/evento/widgets/confirmar_colheita.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/providers/safra_providers.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/aviso_em_caixa.dart';
import 'package:defulo/shared/widgets/campo_de_data.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Encerra a [safra] com o total colhido, ou corrige um encerramento.
class EncerrarSafraScreen extends ConsumerStatefulWidget {
  final SafraLocal safra;

  const EncerrarSafraScreen({super.key, required this.safra});

  @override
  ConsumerState<EncerrarSafraScreen> createState() =>
      _EncerrarSafraScreenState();
}

class _EncerrarSafraScreenState extends ConsumerState<EncerrarSafraScreen> {
  /// Quantos quilos vale cada unidade.
  static const _unidades = {
    'Sacas de 60 kg': SafraLocal.kgPorSaca,
    'Toneladas': 1000.0,
    'Quilos': 1.0,
  };

  final _formKey = GlobalKey<FormState>();
  late DateTime _dia =
      widget.safra.encerradaEm ?? DateUtils.dateOnly(DateTime.now());
  late String _unidade =
      widget.safra.aberta ? _unidades.keys.first : _unidades.keys.last;
  late final _total = TextEditingController(
      text: Formatos.numeroParaCampo(widget.safra.producaoKg));

  @override
  void dispose() {
    _total.dispose();
    super.dispose();
  }

  /// A safra como ficaria, ou null se o total ainda não vale.
  SafraLocal? get _encerrada {
    final total = Formatos.lerNumero(_total.text);
    return total == null || total < 0
        ? null
        : widget.safra.comEncerramento(
            em: _dia, producaoKg: total * _unidades[_unidade]!);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dia.isBefore(widget.safra.dataPlantio)) {
      mostrarAviso(context, 'A safra não pode ser encerrada antes do plantio.');
      return;
    }
    if (_dia.isAfter(DateTime.now())) {
      mostrarAviso(context, 'O encerramento não pode ter data futura.');
      return;
    }
    if (!await confirmarColheita(context, ref,
        talhaoId: widget.safra.talhaoId, dia: _dia)) {
      return;
    }
    final id = await ref.read(safraFormProvider.notifier).salvar(_encerrada!);
    if (!mounted) return;
    if (id == null) {
      mostrarAviso(context, ref.read(safraFormProvider).errorMessage!);
      return;
    }
    mostrarAviso(context, 'Safra encerrada.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FormularioPadrao(
      titulo: widget.safra.aberta ? 'Encerrar Safra' : 'Corrigir Colheita',
      contexto: '${widget.safra.nome}. Área plantada: '
          '${Formatos.hectares(widget.safra.areaHa)}.',
      formKey: _formKey,
      rotuloDeSalvar: widget.safra.aberta ? 'Encerrar' : 'Salvar',
      salvando: ref.watch(safraFormProvider).isLoading,
      aoSalvar: _salvar,
      campos: [
        CampoDeData(
          label: 'Fim da colheita',
          valor: _dia,
          aoMudar: (dia) => setState(() => _dia = dia),
        ),
        DeFuloTextInput(
          label: 'Total colhido no talhão',
          hint: 'Use 0 se a lavoura foi perdida',
          controller: _total,
          prefixIcon: Icons.agriculture,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          validator: Validadores.naoNegativo(obrigatorio: true),
        ),
        DropdownButtonFormField<String>(
          initialValue: _unidade,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Unidade'),
          items: [
            for (final unidade in _unidades.keys)
              DropdownMenuItem(value: unidade, child: Text(unidade)),
          ],
          onChanged: (unidade) => setState(() => _unidade = unidade!),
        ),
        ListenableBuilder(
          listenable: _total,
          builder: (context, _) {
            final produtividade = _encerrada?.produtividade;
            return produtividade == null
                ? const SizedBox.shrink()
                : AvisoEmCaixa(
                    texto: 'Produtividade: '
                        '${Formatos.numero(produtividade)} sacas por hectare',
                    icone: Icons.trending_up,
                    cor: context.cores.sucesso,
                  );
          },
        ),
      ],
    );
  }
}
