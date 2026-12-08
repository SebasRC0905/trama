import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/project_model.dart';

/// Proyectos de ejemplo (assets/data/projects.json) que el usuario puede
/// cargar a su cuenta para explorar la app o hacer una demostración.
class SampleProjectsService {
  final AssetBundle _bundle;

  SampleProjectsService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  // Lee assets/data/projects.json y convierte cada entrada en un Project.
  Future<List<Project>> obtenerEjemplos() async {
    final texto = await _bundle.loadString('assets/data/projects.json');
    final datos = json.decode(texto) as List;
    return datos.map((e) {
      final mapa = Map<String, dynamic>.from(e as Map);
      return Project.fromMap(mapa['id'] as String, mapa);
    }).toList();
  }
}
