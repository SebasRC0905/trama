import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/app_exception.dart';
import 'firestore_errors.dart';
import 'media_repository.dart';

// Guarda imágenes como documentos en usuarios/{uid}/archivos.
// Se usa en lugar de Firebase Storage porque Storage exige el plan de pago.
class FirestoreMediaRepository implements MediaRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _coleccion(String uid) =>
      _db.collection('usuarios').doc(uid).collection('archivos');

  // Sube una imagen ya comprimida. Firestore admite documentos de hasta 1 MB,
  // por eso se rechazan las imágenes de más de 900 KB.
  @override
  Future<String> subirImagen(
    String uid,
    Uint8List bytes, {
    String tipo = 'image/jpeg',
  }) async {
    // Un documento de Firestore admite hasta 1 MiB.
    if (bytes.lengthInBytes > MediaRepository.tamanoMaximo) {
      throw const AppException(
        'La imagen pesa más de 900 KB. Elige una más pequeña.',
      );
    }
    // Id generado en el dispositivo (ver FirestoreProjectRepository).
    final ref = _coleccion(uid).doc();
    await escribirEnFirestore(
      () => ref.set({
        'datos': Blob(bytes),
        'tipo': tipo,
        'tamano': bytes.lengthInBytes,
        'creadoEn': FieldValue.serverTimestamp(),
      }),
    );
    return ref.id;
  }

  // Descarga los bytes de una imagen por su id para mostrarla.
  @override
  Future<Uint8List?> descargarImagen(String uid, String id) {
    return leerDeFirestore(() async {
      final doc = await _coleccion(uid).doc(id).get();
      final blob = doc.data()?['datos'];
      return blob is Blob ? blob.bytes : null;
    });
  }

  // Borra una imagen (por ejemplo, al cambiar la portada o quitar una evidencia).
  @override
  Future<void> eliminarImagen(String uid, String id) {
    return escribirEnFirestore(() => _coleccion(uid).doc(id).delete());
  }
}
