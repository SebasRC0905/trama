import '../models/project_model.dart';

/// Contrato de acceso a los proyectos de un estudiante.
///
/// La app usa [FirestoreProjectRepository] (`usuarios/{uid}/proyectos`);
/// las pruebas usan [MemoryProjectRepository].
abstract class ProjectRepository {
  /// Proyectos del usuario, actualizados en tiempo real.
  Stream<List<Project>> observarProyectos(String uid);

  /// Guarda un proyecto nuevo y devuelve el id asignado.
  Future<String> agregarProyecto(String uid, Project proyecto);

  // Guarda los cambios de un proyecto que ya existe.
  Future<void> actualizarProyecto(String uid, Project proyecto);

  // Borra un proyecto.
  Future<void> eliminarProyecto(String uid, String proyectoId);
}
