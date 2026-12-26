import 'dart:io';
import 'dart:typed_data';

import 'package:defulo/core/config/api_config.dart';
import 'package:defulo/core/database/database.dart';
import 'package:defulo/core/services/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

final fotosDoLaudoProvider =
    Provider<FotosDoLaudo>((ref) => const FotosDoLaudo());

/// Tira a foto do laudo e a guarda no aparelho até o envio.
class FotosDoLaudo {
  const FotosDoLaudo();

  /// Devolve o arquivo guardado, ou null se a pessoa desistir.
  Future<File?> obter(ImageSource origem, {required int usuarioId}) async {
    // Reduzida, a foto mostra o sintoma e sobe mesmo com sinal fraco.
    final foto = await ImagePicker()
        .pickImage(source: origem, maxWidth: 1600, imageQuality: 75);
    if (foto == null) return null;
    final pasta = await DeFuloDatabase.pastaDeFotos(usuarioId);
    await pasta.create(recursive: true);
    // O arquivo original fica em uma pasta temporária, que o sistema limpa.
    final destino = path.join(
        pasta.path, '${const Uuid().v4()}${path.extension(foto.path)}');
    await foto.saveTo(destino);
    return File(destino);
  }
}

/// Bytes da foto: do aparelho ou, se ela veio de outro, do servidor. Null se o
/// laudo não tem foto.
final fotoDoLaudoProvider = FutureProvider.autoDispose
    .family<Uint8List?, ({String? local, String? remota})>((ref, foto) async {
  final local = foto.local == null ? null : File(foto.local!);
  if (local != null && local.existsSync()) return local.readAsBytes();
  if (foto.remota == null) return null;
  final resposta = await ref.read(dioProvider).get<List<int>>(
        '$apiBaseUrl${foto.remota}',
        options: Options(responseType: ResponseType.bytes),
      );
  return Uint8List.fromList(resposta.data!);
});
