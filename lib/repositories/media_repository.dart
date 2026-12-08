import 'dart:typed_data';

/// Contrato para guardar y recuperar imágenes (portadas, capturas de
/// evidencias y foto de perfil).
///
/// La app usa [FirestoreMediaRepository], que guarda cada imagen comprimida
/// como un documento en `usuarios/{uid}/archivos`. Si el proyecto activa
/// Firebase Storage (plan Blaze), basta con otra implementación de este
/// contrato.
abstract class MediaRepository {
  /// Tamaño máximo de una imagen después de comprimirla.
  static const int tamanoMaximo = 900 * 1024;

  /// Guarda la imagen y devuelve su id.
  Future<String> subirImagen(String uid, Uint8List bytes, {String tipo});

  // Devuelve los bytes de una imagen guardada, o null si ya no existe.
  Future<Uint8List?> descargarImagen(String uid, String id);

  // Borra una imagen guardada.
  Future<void> eliminarImagen(String uid, String id);
}
