import 'dart:async';

import '../models/project_model.dart';
import 'project_repository.dart';

/// Proyectos en memoria para pruebas (mismo comportamiento que Firestore:
/// cada cambio vuelve a emitir la lista ordenada por fecha).
class MemoryProjectRepository implements ProjectRepository {
  final _datos = <String, Map<String, Project>>{};
  final _cambios = StreamController<String>.broadcast();
  var _siguienteId = 1;

  // Lista de proyectos del usuario ordenada por fecha, como en Firestore.
  List<Project> _lista(String uid) {
    final lista = [...?_datos[uid]?.values];
    return lista..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  // Emite la lista actual y luego una nueva cada vez que cambia algo.
  @override
  Stream<List<Project>> observarProyectos(String uid) async* {
    yield _lista(uid);
    yield* _cambios.stream.where((u) => u == uid).map((_) => _lista(uid));
  }

  // Crear, actualizar y eliminar: cambian el mapa y avisan del cambio.
  @override
  Future<String> agregarProyecto(String uid, Project proyecto) async {
    final id = 'p${_siguienteId++}';
    (_datos[uid] ??= {})[id] = proyecto.copyWith(id: id);
    _cambios.add(uid);
    return id;
  }

  @override
  Future<void> actualizarProyecto(String uid, Project proyecto) async {
    _datos[uid]?[proyecto.id] = proyecto;
    _cambios.add(uid);
  }

  @override
  Future<void> eliminarProyecto(String uid, String proyectoId) async {
    _datos[uid]?.remove(proyectoId);
    _cambios.add(uid);
  }
}
