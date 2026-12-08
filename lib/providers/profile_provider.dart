import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/career_profile_model.dart';
import '../models/session_user_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';
import '../models/user_model.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/profile_repository.dart';
import '../services/media_service.dart';

/// Estado del estudiante: sus datos, su objetivo profesional y los catálogos
/// (perfiles, habilidades y guías) que se usan para compararlo.
class ProfileProvider extends ChangeNotifier {
  final CatalogRepository _catalogo;
  final ProfileRepository _repository;
  final MediaService _media;

  ProfileProvider(this._catalogo, this._repository, this._media);

  // ------------------------------------------------------------ Catálogos
  List<CareerProfile> _perfiles = [];
  List<Skill> _habilidades = [];
  List<Suggestion> _guias = [];
  bool _catalogoCargado = false;
  String? _errorCatalogo;

  List<CareerProfile> get perfiles => List.unmodifiable(_perfiles);
  List<Skill> get habilidades => List.unmodifiable(_habilidades);
  List<Suggestion> get guias => List.unmodifiable(_guias);
  bool get catalogoCargado => _catalogoCargado;
  String? get errorCatalogo => _errorCatalogo;

  /// Competencias que se pueden asociar a un proyecto.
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

  // Carga los 3 catálogos al mismo tiempo (Future.wait) al abrir la app.
  // Si falla, guarda un mensaje de error para mostrarlo.
  Future<void> cargarCatalogo() async {
    _errorCatalogo = null;
    try {
      final resultados = await Future.wait([
        _catalogo.obtenerPerfiles(),
        _catalogo.obtenerHabilidades(),
        _catalogo.obtenerGuias(),
      ]);
      _perfiles = resultados[0] as List<CareerProfile>;
      _habilidades = resultados[1] as List<Skill>;
      _guias = resultados[2] as List<Suggestion>;
      _catalogoCargado = true;
    } catch (e) {
      _errorCatalogo = 'No se pudo cargar la información de la app.';
    }
    notifyListeners();
  }

  // Buscadores por id dentro de los catálogos ya cargados.
  CareerProfile? perfilPorId(String? id) {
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

  // -------------------------------------------------------------- Usuario
  String? _uid;
  AppUser? _usuario;
  bool _cargandoUsuario = false;
  String? _error;
  Future<void>? _carga;

  AppUser? get usuario => _usuario;
  CareerProfile? get objetivo => perfilPorId(_usuario?.objetivoId);
  bool get cargandoUsuario => _cargandoUsuario;
  String? get error => _error;

  /// Lo llama el ProxyProvider cada vez que cambia la sesión.
  // Cuando cambia la sesión se borra el usuario anterior y se cargan los datos
  // del nuevo. Al cerrar sesión también se limpia la caché de imágenes.
  void actualizarSesion(SessionUser? sesion) {
    if (sesion?.uid == _uid) return;
    _uid = sesion?.uid;
    _usuario = null;
    _error = null;
    _cargandoUsuario = sesion != null;
    _carga = sesion == null ? null : _cargarUsuario(sesion);
    if (sesion == null) _media.limpiarCache();
    // Se avisa después del build en el que se llamó este método.
    scheduleMicrotask(notifyListeners);
  }

  // Lee el documento del usuario en Firestore. Si es su primera vez, lo crea
  // con el nombre y el correo de la cuenta.
  Future<void> _cargarUsuario(SessionUser sesion) async {
    try {
      var usuario = await _repository.obtenerUsuario(sesion.uid);
      if (usuario == null) {
        // Primer inicio de sesión: se crea el documento del estudiante.
        usuario = AppUser(
          id: sesion.uid,
          nombre: sesion.nombre ?? sesion.correo.split('@').first,
          carrera: '',
          correo: sesion.correo,
        );
        await _repository.guardarUsuario(usuario);
      }
      if (_uid == sesion.uid) _usuario = usuario;
    } catch (e) {
      if (_uid == sesion.uid) _error = mensajeDeError(e);
    } finally {
      if (_uid == sesion.uid) {
        _cargandoUsuario = false;
        notifyListeners();
      }
    }
  }

  /// Espera a que terminen de cargarse los datos del usuario.
  Future<void> esperarUsuario() => _carga ?? Future.value();

  Future<void> reintentar(SessionUser sesion) {
    _uid = null;
    actualizarSesion(sesion);
    return esperarUsuario();
  }

  /// Carga los datos de [sesion] y espera a que terminen. Si la carga
  /// anterior de esa misma cuenta falló, vuelve a intentarla (si no, cada
  /// nuevo inicio de sesión mostraría el error viejo).
  Future<void> prepararSesion(SessionUser sesion) {
    if (sesion.uid == _uid && _error != null) return reintentar(sesion);
    actualizarSesion(sesion);
    return esperarUsuario();
  }

  /// Después de registrarse se guarda el nombre capturado. Recibe la sesión
  /// porque el ProxyProvider la entrega hasta el siguiente frame.
  Future<void> completarRegistro(
    SessionUser sesion, {
    required String nombre,
  }) async {
    await prepararSesion(sesion);
    // La cuenta ya existe; si sus datos no cargaron se muestra el error real.
    if (_error != null) throw AppException(_error!);
    if (_usuario?.nombre != nombre) await actualizarUsuario(nombre: nombre);
  }

  // Guarda el objetivo profesional elegido en la pantalla de perfiles.
  Future<void> seleccionarObjetivo(CareerProfile perfil) =>
      _guardar((u) => u.copyWith(objetivoId: perfil.id));

  // Guarda el nombre y la carrera desde "Editar perfil".
  Future<void> actualizarUsuario({String? nombre, String? carrera}) =>
      _guardar((u) => u.copyWith(nombre: nombre, carrera: carrera));

  // Sube la foto nueva, la guarda en el perfil y borra la anterior.
  // Si falla al guardar, borra la foto recién subida.
  Future<void> actualizarFoto(Uint8List bytes) async {
    final anterior = _usuario?.fotoId;
    final nuevaId = await _media.subir(bytes);
    try {
      await _guardar((u) => u.copyWith(fotoId: nuevaId));
    } catch (e) {
      await _media.eliminar(nuevaId);
      rethrow;
    }
    await _media.eliminar(anterior);
  }

  /// Cambia el usuario en pantalla al instante y lo regresa si no se guardó.
  Future<void> _guardar(AppUser Function(AppUser) cambio) async {
    final anterior = _usuario;
    final uid = _uid;
    if (anterior == null) {
      throw const AppException('Tus datos aún se están cargando.');
    }
    _usuario = cambio(anterior);
    notifyListeners();
    try {
      await _repository.guardarUsuario(_usuario!);
    } catch (e) {
      // Solo se deshace si sigue la misma sesión.
      if (_uid == uid) {
        _usuario = anterior;
        notifyListeners();
      }
      rethrow;
    }
  }
}
