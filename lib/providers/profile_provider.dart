import 'package:flutter/material.dart';

import '../models/career_profile_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';
import '../models/user_model.dart';
import '../repositories/profile_repository.dart';

/// Estado del estudiante: sus datos, su objetivo profesional y los catálogos
/// (perfiles, habilidades y guías) que se usan para compararlo.
class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository;

  ProfileProvider(this._repository);

  AppUser? _usuario;
  CareerProfile? _objetivo;
  List<CareerProfile> _perfiles = [];
  List<Skill> _habilidades = [];
  List<Suggestion> _guias = [];
  bool _cargando = false;
  bool _cargado = false;
  String? _error;

  AppUser? get usuario => _usuario;
  CareerProfile? get objetivo => _objetivo;
  List<CareerProfile> get perfiles => List.unmodifiable(_perfiles);
  List<Skill> get habilidades => List.unmodifiable(_habilidades);
  List<Suggestion> get guias => List.unmodifiable(_guias);
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;

  /// Competencias que se pueden asociar a un proyecto nuevo.
  List<Skill> get competencias => _habilidades
      .where((h) => h.categoria == SkillCategory.competencia)
      .toList();

  /// Tecnologías conocidas para el buscador del formulario.
  List<String> get tecnologiasDisponibles {
    final todas = <String>{
      for (final h in _habilidades) ...h.tecnologias,
      for (final h in _habilidades)
        if (h.categoria == SkillCategory.tecnologia) h.nombre,
    };
    return todas.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  Future<void> cargar() async {
    if (_cargando) return;
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final resultados = await Future.wait([
        _repository.obtenerUsuario(),
        _repository.obtenerPerfiles(),
        _repository.obtenerHabilidades(),
        _repository.obtenerGuias(),
        _repository.obtenerObjetivo(),
      ]);
      _usuario = resultados[0] as AppUser;
      _perfiles = resultados[1] as List<CareerProfile>;
      _habilidades = resultados[2] as List<Skill>;
      _guias = resultados[3] as List<Suggestion>;
      final objetivoId = resultados[4] as String?;
      _objetivo = objetivoId == null ? null : perfilPorId(objetivoId);
      _cargado = true;
    } catch (e) {
      _error = 'No se pudo cargar la información del perfil.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  CareerProfile? perfilPorId(String id) {
    for (final p in _perfiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  Skill? habilidadPorId(String id) {
    for (final h in _habilidades) {
      if (h.id == id) return h;
    }
    return null;
  }

  Future<void> seleccionarObjetivo(CareerProfile perfil) async {
    _objetivo = perfil;
    notifyListeners();
    await _repository.guardarObjetivo(perfil.id);
  }

  Future<void> actualizarUsuario({String? nombre, String? carrera}) async {
    final actual = _usuario;
    if (actual == null) return;
    _usuario = actual.copyWith(nombre: nombre, carrera: carrera);
    notifyListeners();
    await _repository.actualizarUsuario(_usuario!);
  }

  /// "Cerrar sesión" en la Etapa 1: se olvida el objetivo elegido.
  Future<void> reiniciar() async {
    _objetivo = null;
    notifyListeners();
    await _repository.guardarObjetivo(null);
  }
}
