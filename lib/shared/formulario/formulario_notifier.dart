import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

/// Situação do salvamento de um formulário.
class EstadoDoFormulario {
  final bool isLoading;
  final String? errorMessage;

  const EstadoDoFormulario({this.isLoading = false, this.errorMessage});
}

/// Salva um registro no banco local e guarda a situação para a tela.
///
/// [_salvar] espera o banco abrir; por isso a tela pode ser aberta antes dele.
class FormularioNotifier<T> extends StateNotifier<EstadoDoFormulario> {
  final Future<int> Function(T item) _salvar;
  final String _mensagemDeErro;

  FormularioNotifier(this._salvar, this._mensagemDeErro)
      : super(const EstadoDoFormulario());

  /// Devolve o id local ou null, com o motivo em `errorMessage`.
  Future<int?> salvar(final T item) async {
    state = const EstadoDoFormulario(isLoading: true);
    try {
      final id = await _salvar(item);
      if (mounted) state = const EstadoDoFormulario();
      return id;
    } catch (e, pilha) {
      Logger().e(_mensagemDeErro, error: e, stackTrace: pilha);
      if (mounted) state = EstadoDoFormulario(errorMessage: _mensagemDeErro);
      return null;
    }
  }
}
