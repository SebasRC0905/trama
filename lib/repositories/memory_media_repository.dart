import 'dart:typed_data';

import '../core/app_exception.dart';
import 'media_repository.dart';

/// Imágenes en memoria para pruebas.
class MemoryMediaRepository implements MediaRepository {
  final archivos = <String, Uint8List>{};
  var _siguienteId = 1;

  // Guarda la imagen en un mapa con el mismo límite de tamaño que Firestore.
  @override
  Future<String> subirImagen(
    String uid,
    Uint8List bytes, {
    String tipo = 'image/jpeg',
  }) async {
    if (bytes.lengthInBytes > MediaRepository.tamanoMaximo) {
      throw const AppException(
        'La imagen pesa más de 900 KB. Elige una más pequeña.',
      );
    }
    final id = 'img${_siguienteId++}';
    archivos[id] = bytes;
    return id;
  }

  @override
  Future<Uint8List?> descargarImagen(String uid, String id) async =>
      archivos[id];

  @override
  Future<void> eliminarImagen(String uid, String id) async {
    archivos.remove(id);
  }
}
