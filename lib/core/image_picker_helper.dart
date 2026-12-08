import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_exception.dart';

/// Pregunta si se usa la cámara o la galería y devuelve la imagen elegida,
/// ya reducida para que pese poco. Devuelve null si el usuario cancela.
Future<Uint8List?> elegirImagen(BuildContext context) async {
  // En web no hay cámara directa: se abre el selector de archivos.
  final origen = kIsWeb
      ? ImageSource.gallery
      : await showModalBottomSheet<ImageSource>(
          context: context,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Tomar foto'),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Elegir de la galería'),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
  // Si el usuario cerró el menú sin elegir, no se hace nada.
  if (origen == null) return null;
  try {
    // Abre la cámara o la galería y reduce la imagen a 1080 px con calidad 70
    // para que pese menos de 900 KB y quepa en un documento de Firestore.
    final archivo = await ImagePicker().pickImage(
      source: origen,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 70,
    );
    return await archivo?.readAsBytes();
  } catch (e) {
    throw const AppException(
      'No se pudo abrir la cámara o la galería. Revisa los permisos.',
    );
  }
}
