import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_exception.dart';
import '../models/session_user_model.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  // Se obtiene al usarse, así la app puede construirse antes de necesitar
  // Firebase (por ejemplo, en pruebas).
  FirebaseAuth get _auth => FirebaseAuth.instance;

  SessionUser? _convertir(User? usuario) {
    if (usuario == null) return null;
    return SessionUser(
      uid: usuario.uid,
      correo: usuario.email ?? '',
      nombre: usuario.displayName,
    );
  }

  @override
  SessionUser? get usuarioActual => _convertir(_auth.currentUser);

  @override
  Stream<SessionUser?> cambiosDeSesion() =>
      _auth.authStateChanges().map(_convertir);

  @override
  Future<SessionUser> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      await credencial.user!.updateDisplayName(nombre);
      return SessionUser(
        uid: credencial.user!.uid,
        correo: correo,
        nombre: nombre,
      );
    } on FirebaseAuthException catch (e) {
      throw AppException(mensajeError(e.code));
    }
  }

  @override
  Future<SessionUser> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      final credencial = await _auth.signInWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      return _convertir(credencial.user)!;
    } on FirebaseAuthException catch (e) {
      throw AppException(mensajeError(e.code));
    }
  }

  @override
  Future<void> restablecerContrasena(String correo) async {
    try {
      await _auth.sendPasswordResetEmail(email: correo);
    } on FirebaseAuthException catch (e) {
      throw AppException(mensajeError(e.code));
    }
  }

  @override
  Future<void> cerrarSesion() => _auth.signOut();

  static String mensajeError(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo.';
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'weak-password':
        return 'La contraseña es muy débil: usa al menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Revisa tu red e inténtalo de nuevo.';
      case 'operation-not-allowed':
        return 'El inicio de sesión con correo no está habilitado.';
      default:
        return 'No se pudo completar la operación ($codigo).';
    }
  }
}
