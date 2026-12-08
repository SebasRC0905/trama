import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/project_model.dart';
import 'firestore_errors.dart';
import 'project_repository.dart';

// CRUD de proyectos en Cloud Firestore. Cada usuario tiene su propia
// subcolección: usuarios/{uid}/proyectos/{idProyecto}.
class FirestoreProjectRepository implements ProjectRepository {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // Ruta de la colección de proyectos del usuario.
  CollectionReference<Map<String, dynamic>> _coleccion(String uid) =>
      _db.collection('usuarios').doc(uid).collection('proyectos');

  // CONSULTAR: escucha la colección en tiempo real. Cada vez que algo cambia,
  // Firestore manda la lista nueva ordenada por fecha (más reciente primero).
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

  // CREAR: guarda un proyecto nuevo con la fecha de creación del servidor.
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

  // ACTUALIZAR: reemplaza los datos del proyecto y la fecha de modificación.
  @override
  Future<void> actualizarProyecto(String uid, Project proyecto) {
    return escribirEnFirestore(
      () => _coleccion(uid).doc(proyecto.id).update({
        ...proyecto.toMap(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      }),
    );
  }

  // ELIMINAR: borra el documento del proyecto.
  @override
  Future<void> eliminarProyecto(String uid, String proyectoId) {
    return escribirEnFirestore(() => _coleccion(uid).doc(proyectoId).delete());
  }
}
