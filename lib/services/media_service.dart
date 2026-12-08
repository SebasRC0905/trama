import 'dart:typed_data';

import '../core/app_exception.dart';
import '../repositories/media_repository.dart';

/// Sube, descarga y borra imágenes del usuario con sesión iniciada.
///
/// Guarda en memoria las imágenes ya descargadas para no pedirlas otra vez
/// cada vez que se dibuja una tarjeta.
class MediaService {
  final MediaRepository _repository;
  final String? Function() _uidActual;
  final _cache = <String, Future<Uint8List?>>{};

  MediaService(this._repository, {required this._uidActual});

  // uid del usuario conectado; si no hay sesión no deja subir imágenes.
  String get _uid =>
      _uidActual() ??
      (throw const AppException('Inicia sesión para guardar imágenes.'));

  // Sube la imagen y la guarda en la caché para mostrarla sin volver a descargarla.
  Future<String> subir(Uint8List bytes) async {
    final id = await _repository.subirImagen(_uid, bytes);
    _cache[id] = Future.value(bytes);
    return id;
  }

  // Devuelve la imagen desde la caché o la descarga la primera vez que se pide.
  Future<Uint8List?> imagen(String id) {
    final uid = _uidActual();
    // Sin sesión no se guarda nada en caché.
    if (uid == null) return Future.value(null);
    return _cache[id] ??= _descargar(uid, id);
  }

  Future<Uint8List?> _descargar(String uid, String id) async {
    try {
      return await _repository.descargarImagen(uid, id);
    } catch (_) {
      // Si falla (por ejemplo, sin conexión) se podrá reintentar después.
      _cache.remove(id);
      return null;
    }
  }

  /// Borra la imagen; si falla no interrumpe la acción principal.
  Future<void> eliminar(String? id) async {
    if (id == null) return;
    _cache.remove(id);
    try {
      await _repository.eliminarImagen(_uid, id);
    } catch (_) {}
  }

  // Vacía la caché al cerrar sesión para no mostrar imágenes de otra cuenta.
  void limpiarCache() => _cache.clear();
}
