import '../models/session_user_model.dart';

/// Contrato de autenticación. La app usa [FirebaseAuthRepository]; las
/// pruebas usan [MemoryAuthRepository].
///
/// Los métodos lanzan `AppException` con un mensaje en español.
abstract class AuthRepository {
  SessionUser? get usuarioActual;

  /// Emite el usuario al iniciar o cerrar sesión (null si no hay sesión).
  Stream<SessionUser?> cambiosDeSesion();

  Future<SessionUser> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  });

  Future<SessionUser> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  Future<void> restablecerContrasena(String correo);

  Future<void> cerrarSesion();
}
