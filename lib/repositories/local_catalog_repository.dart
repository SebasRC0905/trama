import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/career_profile_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';
import 'catalog_repository.dart';

class LocalCatalogRepository implements CatalogRepository {
  final AssetBundle _bundle;

  LocalCatalogRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  Future<List<Map<String, dynamic>>> _leerLista(String archivo) async {
    final texto = await _bundle.loadString('assets/data/$archivo');
    final datos = json.decode(texto) as List;
    return datos.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Future<List<CareerProfile>> obtenerPerfiles() async {
    final lista = await _leerLista('profiles.json');
    return lista
        .map((m) => CareerProfile.fromMap(m['id'] as String, m))
        .toList();
  }

  @override
  Future<List<Skill>> obtenerHabilidades() async {
    final lista = await _leerLista('skills.json');
    return lista.map((m) => Skill.fromMap(m['id'] as String, m)).toList();
  }

  @override
  Future<List<Suggestion>> obtenerGuias() async {
    final lista = await _leerLista('suggestions.json');
    return lista.map(Suggestion.fromMap).toList();
  }
}
