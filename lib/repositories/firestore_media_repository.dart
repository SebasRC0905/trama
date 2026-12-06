import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/app_exception.dart';
import 'firestore_errors.dart';
import 'media_repository.dart';

class FirestoreMediaRepository implements MediaRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _coleccion(String uid) =>
      _db.collection('usuarios').doc(uid).collection('archivos');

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

  @override
  Future<Uint8List?> descargarImagen(String uid, String id) {
    return leerDeFirestore(() async {
      final doc = await _coleccion(uid).doc(id).get();
      final blob = doc.data()?['datos'];
      return blob is Blob ? blob.bytes : null;
    });
  }

  @override
  Future<void> eliminarImagen(String uid, String id) {
    return escribirEnFirestore(() => _coleccion(uid).doc(id).delete());
  }
}
