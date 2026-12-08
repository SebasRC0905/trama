import '../models/user_model.dart';
import 'profile_repository.dart';

/// Usuarios en memoria para pruebas.
class MemoryProfileRepository implements ProfileRepository {
  // Usuarios guardados en un mapa: uid -> datos.
  final _usuarios = <String, AppUser>{};

  @override
  Future<AppUser?> obtenerUsuario(String uid) async => _usuarios[uid];

  @override
  Future<void> guardarUsuario(AppUser usuario) async {
    _usuarios[usuario.id] = usuario;
  }
}
