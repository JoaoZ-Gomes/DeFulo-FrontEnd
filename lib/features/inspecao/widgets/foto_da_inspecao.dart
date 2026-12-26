import 'dart:io';

import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Foto do laudo no formulário, com tirar, escolher da galeria e remover.
class FotoDaInspecao extends StatelessWidget {
  final File? foto;
  final ValueChanged<ImageSource> aoObter;
  final VoidCallback aoRemover;

  const FotoDaInspecao({
    super.key,
    required this.foto,
    required this.aoObter,
    required this.aoRemover,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (foto != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRaios.sm),
            child: Image.file(
              foto!,
              height: 220,
              fit: BoxFit.cover,
              cacheHeight: 660,
              semanticLabel: 'Foto da inspeção',
            ),
          ),
          const SizedBox(height: AppEspacos.xs),
        ],
        Wrap(
          spacing: AppEspacos.xs,
          runSpacing: AppEspacos.xs,
          children: [
            OutlinedButton.icon(
              onPressed: () => aoObter(ImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(foto == null ? 'Tirar foto' : 'Tirar outra'),
            ),
            OutlinedButton.icon(
              onPressed: () => aoObter(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Galeria'),
            ),
            if (foto != null)
              TextButton.icon(
                onPressed: aoRemover,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remover'),
              ),
          ],
        ),
      ],
    );
  }
}
