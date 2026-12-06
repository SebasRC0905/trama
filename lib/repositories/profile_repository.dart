import '../models/user_model.dart';

/// Contrato de acceso a los datos del estudiante (`usuarios/{uid}`), incluido
/// su objetivo profesional y su foto.
abstract class ProfileRepository {
  /// Devuelve null si el usuario todavía no tiene documento.
  Future<AppUser?> obtenerUsuario(String uid);

  /// Crea o actualiza el documento del usuario.
  Future<void> guardarUsuario(AppUser usuario);
}
