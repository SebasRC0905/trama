import '../models/project_model.dart';

/// Contrato de acceso a los proyectos del estudiante.
///
/// Etapa 1: [LocalProjectRepository] lee un JSON de assets.
/// Etapa 2: un FirebaseProjectRepository implementará estos mismos métodos
/// con Cloud Firestore, sin cambiar providers ni pantallas.
abstract class ProjectRepository {
  Future<List<Project>> obtenerProyectos();

  Future<void> agregarProyecto(Project proyecto);

  Future<void> actualizarProyecto(Project proyecto);
}
