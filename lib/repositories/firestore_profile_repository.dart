import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';
import 'firestore_errors.dart';
import 'profile_repository.dart';

// Guarda y lee los datos del estudiante en el documento usuarios/{uid}.
class FirestoreProfileRepository implements ProfileRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _documento(String uid) =>
      _db.collection('usuarios').doc(uid);

  // Lee el documento del usuario. Devuelve null si todavía no existe.
  @override
  Future<AppUser?> obtenerUsuario(String uid) {
    return leerDeFirestore(() async {
      final doc = await _documento(uid).get();
      final datos = doc.data();
      return datos == null ? null : AppUser.fromMap(doc.id, datos);
    });
  }

  // Guarda el usuario. merge: true actualiza solo los campos enviados
  // sin borrar los demás.
  @override
  Future<void> guardarUsuario(AppUser usuario) {
    return escribirEnFirestore(
      () => _documento(usuario.id).set({
        ...usuario.toMap(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)),
    );
  }
}
