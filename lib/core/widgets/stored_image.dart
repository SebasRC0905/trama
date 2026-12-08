import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/media_service.dart';
import '../core_theme.dart';

/// Muestra una imagen subida por el usuario; mientras carga muestra un
/// indicador y, si no existe o falla, la imagen de respaldo de assets.
class StoredImage extends StatelessWidget {
  final String? imagenId;
  final String respaldo;
  final BoxFit fit;
  final double? width;
  final double? height;

  const StoredImage({
    super.key,
    required this.imagenId,
    required this.respaldo,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  // Si no hay imagen subida, muestra la de assets. Si hay, la pide a
  // MediaService con un FutureBuilder y la dibuja cuando llega.
  @override
  Widget build(BuildContext context) {
    final asset = Image.asset(respaldo, fit: fit, width: width, height: height);
    final id = imagenId;
    if (id == null) return asset;
    return FutureBuilder<Uint8List?>(
      // MediaService devuelve el mismo Future para el mismo id (caché).
      future: context.read<MediaService>().imagen(id),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Container(
            width: width,
            height: height,
            color: AppColors.primarioClaro,
            alignment: Alignment.center,
            child: const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final bytes = snapshot.data;
        if (bytes == null) return asset;
        return Image.memory(
          bytes,
          fit: fit,
          width: width,
          height: height,
          gaplessPlayback: true,
        );
      },
    );
  }
}
