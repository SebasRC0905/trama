import 'package:firebase_auth/firebase_auth.dart';

import '../core/app_exception.dart';
import '../models/session_user_model.dart';
import 'auth_repository.dart';

// Implementación real de la autenticación usando Firebase Authentication
// con correo y contraseña.
class FirebaseAuthRepository implements AuthRepository {
  // Se obtiene al usarse, así la app puede construirse antes de necesitar
  // Firebase (por ejemplo, en pruebas).
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // Convierte el usuario de Firebase en nuestro modelo SessionUser para que
  // el resto de la app no dependa directamente de Firebase.
  SessionUser? _convertir(User? usuario) {
    if (usuario == null) return null;
    return SessionUser(
      uid: usuario.uid,
      correo: usuario.email ?? '',
      nombre: usuario.displayName,
    );
  }

  // Usuario con sesión activa. Firebase lo recuerda aunque se cierre la app.
  @override
  SessionUser? get usuarioActual => _convertir(_auth.currentUser);

  // Avisa cada vez que alguien inicia o cierra sesión; SessionProvider lo escucha.
  @override
  Stream<SessionUser?> cambiosDeSesion() =>
      _auth.authStateChanges().map(_convertir);

  // Registro: crea la cuenta en Firebase y guarda el nombre del usuario.
  // Si Firebase responde con error, se traduce a un mensaje en español.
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

  // Inicio de sesión con correo y contraseña.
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

  // Firebase envía el correo para restablecer la contraseña.
  @override
  Future<void> restablecerContrasena(String correo) async {
    try {
      await _auth.sendPasswordResetEmail(email: correo);
    } on FirebaseAuthException catch (e) {
      throw AppException(mensajeError(e.code));
    }
  }

  // Cerrar sesión: Firebase borra la sesión guardada en el dispositivo.
  @override
  Future<void> cerrarSesion() => _auth.signOut();

  // Traduce los códigos de error de Firebase a mensajes claros en español.
  // También lo usa el repositorio en memoria para que las pruebas den los mismos mensajes.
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
