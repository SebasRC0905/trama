import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/project_model.dart';
import '../repositories/project_repository.dart';
import '../services/media_service.dart';

/// Proyectos del usuario con sesión iniciada y sus operaciones CRUD.
///
/// Escucha la colección en tiempo real: después de crear, editar o borrar,
/// la lista se actualiza sola con lo que devuelve el repositorio.
class ProjectsProvider extends ChangeNotifier {
  final ProjectRepository _repository;
  final MediaService _media;

  ProjectsProvider(this._repository, this._media);

  String? _uid;
  StreamSubscription<List<Project>>? _suscripcion;
  List<Project> _proyectos = [];
  bool _cargando = false;
  bool _cargado = false;
  String? _error;

  // Datos que leen las pantallas. La lista es de solo lectura para que nadie
  // la cambie sin pasar por los métodos de este provider.
  List<Project> get proyectos => List.unmodifiable(_proyectos);
  List<Project> get destacados => _proyectos.where((p) => p.destacado).toList();
  int get cantidad => _proyectos.length;
  bool get cargando => _cargando;
  bool get cargado => _cargado;
  String? get error => _error;

  String get _uidRequerido =>
      _uid ?? (throw const AppException('Inicia sesión para continuar.'));

  /// Lo llama el ProxyProvider cada vez que cambia la sesión.
  // Cuando cambia el usuario se cancela la escucha anterior, se vacía la lista
  // y se empieza a escuchar la colección del nuevo usuario.
  void actualizarSesion(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _suscripcion?.cancel();
    _suscripcion = null;
    _proyectos = [];
    _cargado = false;
    _error = null;
    _cargando = uid != null;
    if (uid != null) _escuchar(uid);
    // Se avisa después del build en el que se llamó este método.
    scheduleMicrotask(notifyListeners);
  }

  // Se suscribe al stream de Firestore. Cada lista nueva se ordena por fecha y
  // se avisa a las pantallas; si hay error se guarda el mensaje para mostrarlo.
  void _escuchar(String uid) {
    _suscripcion = _repository
        .observarProyectos(uid)
        .listen(
          (lista) {
            _proyectos = [...lista]..sort((a, b) => b.fecha.compareTo(a.fecha));
            _cargando = false;
            _cargado = true;
            _error = null;
            notifyListeners();
          },
          onError: (Object e) {
            _cargando = false;
            _error = mensajeDeError(e);
            notifyListeners();
          },
        );
  }

  // Botón "Reintentar" de las pantallas de error: vuelve a escuchar la colección.
  void reintentar() {
    final uid = _uid;
    if (uid == null) return;
    _suscripcion?.cancel();
    _error = null;
    _cargando = true;
    notifyListeners();
    _escuchar(uid);
  }

  // Busca un proyecto en la lista cargada por su id.
  Project? buscarPorId(String id) {
    for (final p in _proyectos) {
      if (p.id == id) return p;
    }
    return null;
  }

  // ---------------------------------------------------------------- CRUD

  /// Sube la imagen, ejecuta [guardar] con su id y, si guardar falla, borra
  /// la imagen para que no quede huérfana.
  Future<T> _conImagen<T>(
    Uint8List? imagen,
    Future<T> Function(String? imagenId) guardar,
  ) async {
    final imagenId = imagen == null ? null : await _media.subir(imagen);
    try {
      return await guardar(imagenId);
    } catch (e) {
      await _media.eliminar(imagenId);
      rethrow;
    }
  }

  /// Versión más reciente del proyecto, para no escribir sobre cambios hechos
  /// mientras una pantalla tenía una copia vieja.
  Project _actual(Project proyecto) => buscarPorId(proyecto.id) ?? proyecto;

  /// Crea el proyecto (y sube su portada si se eligió una).
  // CREAR un proyecto: sube la portada (si hay) y guarda el proyecto en Firestore.
  Future<Project> crear(Project proyecto, {Uint8List? imagen}) {
    final uid = _uidRequerido;
    return _conImagen(imagen, (imagenId) async {
      final nuevo = proyecto.copyWith(imagenId: imagenId);
      final id = await _repository.agregarProyecto(uid, nuevo);
      return nuevo.copyWith(id: id);
    });
  }

  // EDITAR un proyecto: guarda los cambios y, si cambió la portada, borra la anterior.
  Future<void> actualizar(
    Project proyecto, {
    Uint8List? nuevaImagen,
    bool quitarImagen = false,
  }) async {
    final uid = _uidRequerido;
    final imagenAnterior = buscarPorId(proyecto.id)?.imagenId;
    final cambiado = await _conImagen(nuevaImagen, (imagenId) async {
      final conPortada = imagenId != null
          ? proyecto.copyWith(imagenId: imagenId)
          : proyecto.copyWith(quitarImagen: quitarImagen);
      await _repository.actualizarProyecto(uid, conPortada);
      return conPortada;
    });
    // Si la portada cambió, se borra la anterior.
    if (imagenAnterior != cambiado.imagenId) {
      await _media.eliminar(imagenAnterior);
    }
  }

  /// Borra el proyecto junto con su portada y las imágenes de sus evidencias.
  // ELIMINAR: borra el documento y también sus imágenes para no dejar basura.
  Future<void> eliminar(Project proyecto) async {
    final actual = _actual(proyecto);
    await _repository.eliminarProyecto(_uidRequerido, actual.id);
    await _media.eliminar(actual.imagenId);
    for (final evidencia in actual.evidencias) {
      await _media.eliminar(evidencia.archivoId);
    }
  }

  // Botón de estrella: marca o desmarca el proyecto como destacado.
  Future<void> alternarDestacado(Project proyecto) {
    final actual = _actual(proyecto);
    return _repository.actualizarProyecto(
      _uidRequerido,
      actual.copyWith(destacado: !actual.destacado),
    );
  }

  // Agrega una evidencia al proyecto (sube la imagen si es una captura).
  Future<void> agregarEvidencia(
    Project proyecto,
    Evidence evidencia, {
    Uint8List? imagen,
  }) {
    final uid = _uidRequerido;
    return _conImagen(imagen, (imagenId) {
      final nueva = Evidence(
        tipo: evidencia.tipo,
        titulo: evidencia.titulo,
        valor: evidencia.valor,
        archivoId: imagenId,
      );
      // Se lee el proyecto justo antes de guardar: si mientras se subía la
      // imagen se agregó otra evidencia, no se pierde.
      final actual = _actual(proyecto);
      return _repository.actualizarProyecto(
        uid,
        actual.copyWith(evidencias: [...actual.evidencias, nueva]),
      );
    });
  }

  // Quita una evidencia de la lista del proyecto y borra su imagen.
  Future<void> eliminarEvidencia(Project proyecto, Evidence evidencia) async {
    final actual = _actual(proyecto);
    await _repository.actualizarProyecto(
      _uidRequerido,
      actual.copyWith(evidencias: [...actual.evidencias]..remove(evidencia)),
    );
    await _media.eliminar(evidencia.archivoId);
  }

  /// Copia los proyectos de ejemplo a la cuenta del usuario.
  Future<void> cargarEjemplos(List<Project> ejemplos) async {
    final uid = _uidRequerido;
    for (final proyecto in ejemplos) {
      await _repository.agregarProyecto(uid, proyecto);
    }
  }

  // Cancela la escucha de Firestore cuando el provider se destruye.
  @override
  void dispose() {
    _suscripcion?.cancel();
    super.dispose();
  }
}
