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

  SessionProvider(this._auth) {
    _suscripcion = _auth.cambiosDeSesion().listen((usuario) {
      _usuario = usuario;
      if (!_estadoInicial.isCompleted) _estadoInicial.complete();
      notifyListeners();
    });
  }

  SessionUser? get usuario => _usuario;
  bool get autenticado => _usuario != null;
  bool get procesando => _procesando;

  /// Se completa cuando ya se sabe si había una sesión guardada.
  Future<void> esperarEstadoInicial() => _estadoInicial.future;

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

  @override
  void dispose() {
    _suscripcion.cancel();
    super.dispose();
  }
}
