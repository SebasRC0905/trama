import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/career_profile_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';
import '../models/user_model.dart';
import 'profile_repository.dart';

class LocalProfileRepository implements ProfileRepository {
  final AssetBundle _bundle;
  AppUser? _usuario;
  String? _objetivoId;

  LocalProfileRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  Future<dynamic> _leer(String archivo) async {
    final texto = await _bundle.loadString('assets/data/$archivo');
    return json.decode(texto);
  }

  Future<List<Map<String, dynamic>>> _leerLista(String archivo) async {
    final datos = await _leer(archivo) as List;
    return datos.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  @override
  Future<AppUser> obtenerUsuario() async {
    if (_usuario == null) {
      final mapa = Map<String, dynamic>.from(await _leer('user.json') as Map);
      _usuario = AppUser.fromMap(mapa['id'] as String, mapa);
    }
    return _usuario!;
  }

  @override
  Future<void> actualizarUsuario(AppUser usuario) async {
    _usuario = usuario;
  }

  @override
  Future<void> guardarObjetivo(String? perfilId) async {
    _objetivoId = perfilId;
  }

  @override
  Future<String?> obtenerObjetivo() async => _objetivoId;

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
