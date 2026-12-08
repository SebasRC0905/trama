import 'dart:async';

import 'package:flutter/material.dart';

import '../models/session_user_model.dart';
import '../repositories/auth_repository.dart';

/// Estado de la sesión: quién inició sesión y si hay una operación en curso.
///
/// Los métodos lanzan `AppException` con el mensaje para el usuario.
class SessionProvider extends ChangeNotifier {
  final AuthRepository _auth;
  late final StreamSubscription<SessionUser?> _suscripcion;
  final _estadoInicial = Completer<void>();

  SessionUser? _usuario;
  bool _procesando = false;

  // Al crearse se suscribe a los cambios de sesión de Firebase. Así la app sabe
  // si ya había alguien conectado y reacciona si la sesión se cierra sola.
  SessionProvider(this._auth) {
    _suscripcion = _auth.cambiosDeSesion().listen((usuario) {
      _usuario = usuario;
      if (!_estadoInicial.isCompleted) _estadoInicial.complete();
      notifyListeners();
    });
  }

  // Getters que leen las pantallas: usuario actual, si hay sesión y si hay
  // una operación en curso (para mostrar el indicador de carga en los botones).
  SessionUser? get usuario => _usuario;
  bool get autenticado => _usuario != null;
  bool get procesando => _procesando;

  /// Se completa cuando ya se sabe si había una sesión guardada.
  Future<void> esperarEstadoInicial() => _estadoInicial.future;

  // Registro, inicio de sesión, recuperación y cierre de sesión. Todos pasan por
  // _ejecutar para encender y apagar el estado de carga.
  Future<void> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) => _ejecutar(() async {
    _usuario = await _auth.registrar(
      nombre: nombre,
      correo: correo,
      contrasena: contrasena,
    );
  });

  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  }) => _ejecutar(() async {
    _usuario = await _auth.iniciarSesion(
      correo: correo,
      contrasena: contrasena,
    );
  });

  Future<void> restablecerContrasena(String correo) =>
      _ejecutar(() => _auth.restablecerContrasena(correo));

  Future<void> cerrarSesion() => _ejecutar(() async {
    await _auth.cerrarSesion();
    _usuario = null;
  });

  // Marca procesando = true, ejecuta la acción y al final lo regresa a false
  // pase lo que pase (finally). notifyListeners() redibuja las pantallas.
  Future<void> _ejecutar(Future<void> Function() accion) async {
    _procesando = true;
    notifyListeners();
    try {
      await accion();
    } finally {
      _procesando = false;
      notifyListeners();
    }
  }

  // Cancela la suscripción cuando el provider se destruye.
  @override
  void dispose() {
    _suscripcion.cancel();
    super.dispose();
  }
}
