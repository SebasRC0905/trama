import '../models/career_profile_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';
import '../models/user_model.dart';

/// Contrato de acceso al estudiante y a los catálogos de referencia
/// (perfiles profesionales, habilidades y guías de mejora).
abstract class ProfileRepository {
  Future<AppUser> obtenerUsuario();

  Future<void> actualizarUsuario(AppUser usuario);

  Future<void> guardarObjetivo(String? perfilId);

  Future<String?> obtenerObjetivo();

  Future<List<CareerProfile>> obtenerPerfiles();

  Future<List<Skill>> obtenerHabilidades();

  Future<List<Suggestion>> obtenerGuias();
}
