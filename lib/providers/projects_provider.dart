import 'package:flutter/material.dart';

import '../models/project_model.dart';
import '../repositories/project_repository.dart';

class ProjectsProvider extends ChangeNotifier {
  final ProjectRepository _repository;

  ProjectsProvider(this._repository);

  List<Project> _proyectos = [];
  bool _cargando = false;
  bool _cargado = false;
  String? _error;

  List<Project> get proyectos => List.unmodifiable(_proyectos);
  List<Project> get destacados => _proyectos.where((p) => p.destacado).toList();
  int get cantidad => _proyectos.length;
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;

  Future<void> cargar() async {
    if (_cargando) return;
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final lista = await _repository.obtenerProyectos();
      _proyectos = [...lista]..sort((a, b) => b.fecha.compareTo(a.fecha));
      _cargado = true;
    } catch (e) {
      _error = 'No se pudieron cargar los proyectos.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Project? buscarPorId(String id) {
    for (final p in _proyectos) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> agregar(Project proyecto) async {
    await _repository.agregarProyecto(proyecto);
    _proyectos = [proyecto, ..._proyectos];
    notifyListeners();
  }

  Future<void> alternarDestacado(String id) async {
    final actual = buscarPorId(id);
    if (actual == null) return;
    await _reemplazar(actual.copyWith(destacado: !actual.destacado));
  }

  Future<void> agregarEvidencia(String id, Evidence evidencia) async {
    final actual = buscarPorId(id);
    if (actual == null) return;
    await _reemplazar(
      actual.copyWith(evidencias: [...actual.evidencias, evidencia]),
    );
  }

  Future<void> _reemplazar(Project cambiado) async {
    _proyectos = [
      for (final p in _proyectos) p.id == cambiado.id ? cambiado : p,
    ];
    notifyListeners();
    await _repository.actualizarProyecto(cambiado);
  }
}
