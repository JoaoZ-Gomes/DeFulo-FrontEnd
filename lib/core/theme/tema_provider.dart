import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Guarda a escolha de tema em um arquivo pequeno no aparelho.
class TemaSalvo {
  const TemaSalvo();

  Future<File> _arquivo() async =>
      File(p.join((await getApplicationSupportDirectory()).path, 'tema.txt'));

  /// Tema escolhido; sem escolha ou com falha de leitura, segue o aparelho.
  Future<ThemeMode> ler() async {
    try {
      final arquivo = await _arquivo();
      if (!arquivo.existsSync()) return ThemeMode.system;
      return ThemeMode.values.asNameMap()[await arquivo.readAsString()] ??
          ThemeMode.system;
    } catch (e) {
      Logger().w('Não foi possível ler o tema salvo', error: e);
      return ThemeMode.system;
    }
  }

  Future<void> gravar(final ThemeMode tema) async {
    try {
      await (await _arquivo()).writeAsString(tema.name);
    } catch (e) {
      Logger().w('Não foi possível salvar o tema', error: e);
    }
  }
}

final temaSalvoProvider = Provider<TemaSalvo>((ref) => const TemaSalvo());

/// Tema lido antes da primeira tela, para o app não piscar ao abrir.
final temaInicialProvider = Provider<ThemeMode>((ref) => ThemeMode.system);

final temaProvider =
    NotifierProvider<TemaNotifier, ThemeMode>(TemaNotifier.new);

class TemaNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.watch(temaInicialProvider);

  Future<void> escolher(final ThemeMode tema) {
    state = tema;
    return ref.read(temaSalvoProvider).gravar(tema);
  }
}
