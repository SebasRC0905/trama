import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/project_model.dart';
import 'project_repository.dart';

class LocalProjectRepository implements ProjectRepository {
  static const _ruta = 'assets/data/projects.json';

  final AssetBundle _bundle;
  List<Project>? _cache;

  LocalProjectRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  @override
  Future<List<Project>> obtenerProyectos() async {
    if (_cache == null) {
      final texto = await _bundle.loadString(_ruta);
      final datos = json.decode(texto) as List;
      _cache = datos.map((e) {
        final mapa = Map<String, dynamic>.from(e as Map);
        return Project.fromMap(mapa['id'] as String, mapa);
      }).toList();
    }
    return List.unmodifiable(_cache!);
  }

  // En la Etapa 1 los cambios viven en memoria mientras la app está abierta.
  @override
  Future<void> agregarProyecto(Project proyecto) async {
    await obtenerProyectos();
    _cache!.insert(0, proyecto);
  }

  @override
  Future<void> actualizarProyecto(Project proyecto) async {
    await obtenerProyectos();
    final indice = _cache!.indexWhere((p) => p.id == proyecto.id);
    if (indice != -1) _cache![indice] = proyecto;
  }
}
