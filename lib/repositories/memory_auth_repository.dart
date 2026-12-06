import 'dart:async';

import '../core/app_exception.dart';
import '../models/session_user_model.dart';
import 'auth_repository.dart';
import 'firebase_auth_repository.dart';

/// Autenticación en memoria para pruebas: mismas reglas y mensajes que
/// Firebase, sin red.
class MemoryAuthRepository implements AuthRepository {
  final _cuentas = <String, ({String contrasena, SessionUser usuario})>{};
  final _cambios = StreamController<SessionUser?>.broadcast();
  SessionUser? _actual;

  MemoryAuthRepository({SessionUser? sesionInicial}) : _actual = sesionInicial;

  @override
  SessionUser? get usuarioActual => _actual;

  @override
  Stream<SessionUser?> cambiosDeSesion() async* {
    yield _actual;
    yield* _cambios.stream;
  }

  void _emitir(SessionUser? usuario) {
    _actual = usuario;
    _cambios.add(usuario);
  }

  @override
  Future<SessionUser> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    final clave = correo.trim().toLowerCase();
    if (_cuentas.containsKey(clave)) {
      throw AppException(
        FirebaseAuthRepository.mensajeError('email-already-in-use'),
      );
    }
    if (contrasena.length < 6) {
      throw AppException(FirebaseAuthRepository.mensajeError('weak-password'));
    }
    final usuario = SessionUser(
      uid: 'uid-${_cuentas.length + 1}',
      correo: clave,
      nombre: nombre,
    );
    _cuentas[clave] = (contrasena: contrasena, usuario: usuario);
    _emitir(usuario);
    return usuario;
  }

  @override
  Future<SessionUser> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    final cuenta = _cuentas[correo.trim().toLowerCase()];
    if (cuenta == null || cuenta.contrasena != contrasena) {
      throw AppException(
        FirebaseAuthRepository.mensajeError('invalid-credential'),
      );
    }
    _emitir(cuenta.usuario);
    return cuenta.usuario;
  }

  @override
  Future<void> restablecerContrasena(String correo) async {}

  @override
  Future<void> cerrarSesion() async => _emitir(null);
}
