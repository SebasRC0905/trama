import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/career_profile_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';
import 'catalog_repository.dart';

// Lee los catálogos fijos (perfiles, habilidades y guías) desde los
// archivos JSON de assets/data. No necesita internet.
class LocalCatalogRepository implements CatalogRepository {
  final AssetBundle _bundle;

  LocalCatalogRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  // Abre un JSON de assets y lo convierte en una lista de mapas.
  Future<List<Map<String, dynamic>>> _leerLista(String archivo) async {
    final texto = await _bundle.loadString('assets/data/$archivo');
    final datos = json.decode(texto) as List;
    return datos.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // Los 5 perfiles profesionales que el estudiante puede elegir como objetivo.
  @override
  Future<List<CareerProfile>> obtenerPerfiles() async {
    final lista = await _leerLista('profiles.json');
    return lista
        .map((m) => CareerProfile.fromMap(m['id'] as String, m))
        .toList();
  }

  // Catálogo de habilidades con las tecnologías que respaldan a cada una.
  @override
  Future<List<Skill>> obtenerHabilidades() async {
    final lista = await _leerLista('skills.json');
    return lista.map((m) => Skill.fromMap(m['id'] as String, m)).toList();
  }

  // Guías de pasos que se muestran en Sugerencias.
  @override
  Future<List<Suggestion>> obtenerGuias() async {
    final lista = await _leerLista('suggestions.json');
    return lista.map(Suggestion.fromMap).toList();
  }
}
