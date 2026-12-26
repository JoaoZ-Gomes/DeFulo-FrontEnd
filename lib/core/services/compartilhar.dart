import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

final compartilharProvider =
    Provider<Compartilhar>((ref) => const Compartilhar());

/// Abre a lista de apps do aparelho para enviar ou guardar um arquivo.
class Compartilhar {
  const Compartilhar();

  Future<void> pdf(final String nome, final Uint8List conteudo) async {
    final arquivo = File(path.join((await getTemporaryDirectory()).path, nome));
    await arquivo.writeAsBytes(conteudo);
    await SharePlus.instance.share(
        ShareParams(files: [XFile(arquivo.path, mimeType: 'application/pdf')]));
  }
}
