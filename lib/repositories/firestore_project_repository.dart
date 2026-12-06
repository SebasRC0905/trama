import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/project_model.dart';
import 'firestore_errors.dart';
import 'project_repository.dart';

class FirestoreProjectRepository implements ProjectRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _coleccion(String uid) =>
      _db.collection('usuarios').doc(uid).collection('proyectos');

  @override
  Stream<List<Project>> observarProyectos(String uid) {
    return _coleccion(uid)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map(
          (consulta) => consulta.docs
              .map((doc) => Project.fromMap(doc.id, doc.data()))
              .toList(),
        )
        .handleError((Object e) => throw errorDeFirestore(e));
  }

  @override
  Future<String> agregarProyecto(String uid, Project proyecto) async {
    // El id se genera en el dispositivo: así se conoce aunque no haya
    // conexión y no se crean duplicados si el usuario vuelve a intentar.
    final ref = _coleccion(uid).doc();
    await escribirEnFirestore(
      () => ref.set({
        ...proyecto.toMap(),
        'creadoEn': FieldValue.serverTimestamp(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      }),
    );
    return ref.id;
  }

  @override
  Future<void> actualizarProyecto(String uid, Project proyecto) {
    return escribirEnFirestore(
      () => _coleccion(uid).doc(proyecto.id).update({
        ...proyecto.toMap(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> eliminarProyecto(String uid, String proyectoId) {
    return escribirEnFirestore(() => _coleccion(uid).doc(proyectoId).delete());
  }
}
