import '../models/session_user_model.dart';

/// Contrato de autenticación. La app usa [FirebaseAuthRepository]; las
/// pruebas usan [MemoryAuthRepository].
///
/// Los métodos lanzan `AppException` con un mensaje en español.
abstract class AuthRepository {
  // Usuario conectado en este momento (null si nadie ha iniciado sesión).
  SessionUser? get usuarioActual;

  /// Emite el usuario al iniciar o cerrar sesión (null si no hay sesión).
  Stream<SessionUser?> cambiosDeSesion();

  // Crea una cuenta nueva con nombre, correo y contraseña.
  Future<SessionUser> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  });

  // Entra con una cuenta que ya existe.
  Future<SessionUser> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  // Envía al correo un enlace para crear una contraseña nueva.
  Future<void> restablecerContrasena(String correo);

  // Cierra la sesión actual.
  Future<void> cerrarSesion();
}
