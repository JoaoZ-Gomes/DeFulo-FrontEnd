import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/safra/providers/safra_providers.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:defulo/shared/validadores.dart';
import 'package:defulo/shared/widgets/campo_de_data.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/formulario_padrao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abre uma safra no [talhao] ou, com [safraExistente], corrige os dados dela.
class NovaSafraScreen extends ConsumerStatefulWidget {
  final TalhaoLocal talhao;
  final SafraLocal? safraExistente;

  const NovaSafraScreen({super.key, required this.talhao, this.safraExistente});

  @override
  ConsumerState<NovaSafraScreen> createState() => _NovaSafraScreenState();
}

class _NovaSafraScreenState extends ConsumerState<NovaSafraScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _cultura = TextEditingController(
      text: widget.safraExistente?.cultura ?? widget.talhao.culturaAtual);
  late final _cultivar =
      TextEditingController(text: widget.safraExistente?.cultivar);
  late final _area = TextEditingController(
      text: Formatos.numeroParaCampo(
          widget.safraExistente?.areaHa ?? widget.talhao.area));
  late DateTime _plantio =
      widget.safraExistente?.dataPlantio ?? DateUtils.dateOnly(DateTime.now());

  bool get _editando => widget.safraExistente != null;

  @override
  void dispose() {
    _cultura.dispose();
    _cultivar.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final existente = widget.safraExistente;
    if (existente?.encerradaEm?.isBefore(_plantio) ?? false) {
      mostrarAviso(context, 'O plantio não pode ser depois do encerramento.');
      return;
    }

    final cultivar = _cultivar.text.trim();
    final id = await ref.read(safraFormProvider.notifier).salvar(SafraLocal(
          id: existente?.id,
          talhaoId: widget.talhao.id!,
          cultura: _cultura.text.trim(),
          cultivar: cultivar.isEmpty ? null : cultivar,
          dataPlantio: _plantio,
          areaHa: Formatos.lerNumero(_area.text)!,
          encerradaEm: existente?.encerradaEm,
          producaoKg: existente?.producaoKg,
        ));
    if (!mounted) return;
    if (id == null) {
      mostrarAviso(context, ref.read(safraFormProvider).errorMessage!);
      return;
    }
    mostrarAviso(context, _editando ? 'Safra atualizada.' : 'Safra aberta.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return FormularioPadrao(
      titulo: _editando ? 'Editar Safra' : 'Abrir Safra',
      contexto: _editando
          ? 'Talhão: ${widget.talhao.nome}'
          : 'Talhão: ${widget.talhao.nome}. Os próximos eventos e laudos '
              'entram nesta safra.',
      formKey: _formKey,
      rotuloDeSalvar: _editando ? 'Salvar Alterações' : 'Abrir Safra',
      salvando: ref.watch(safraFormProvider).isLoading,
      aoSalvar: _salvar,
      campos: [
        DeFuloTextInput(
          label: 'Cultura',
          hint: 'Ex.: Soja',
          controller: _cultura,
          prefixIcon: Icons.grass,
          maxLength: 50,
          validator: Validadores.obrigatorio('Informe a cultura.'),
        ),
        DeFuloTextInput(
          label: 'Cultivar (opcional)',
          hint: 'Variedade ou híbrido plantado',
          controller: _cultivar,
          prefixIcon: Icons.spa_outlined,
          maxLength: 100,
        ),
        CampoDeData(
          label: 'Data de plantio',
          valor: _plantio,
          aoMudar: (dia) => setState(() => _plantio = dia),
        ),
        DeFuloTextInput(
          label: 'Área plantada (hectares)',
          hint: 'Ex.: 50,5',
          controller: _area,
          prefixIcon: Icons.straighten,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          validator: Validadores.area(),
        ),
      ],
    );
  }
}
