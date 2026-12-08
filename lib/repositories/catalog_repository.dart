import '../models/career_profile_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';

/// Catálogos de referencia: perfiles profesionales, habilidades y guías.
///
/// Son datos fijos que mantiene el equipo (no los edita el usuario), por eso
/// viven en assets y no en Firestore. Ver [LocalCatalogRepository].
abstract class CatalogRepository {
  // Perfiles profesionales, habilidades y guías de sugerencias.
  Future<List<CareerProfile>> obtenerPerfiles();

  Future<List<Skill>> obtenerHabilidades();

  Future<List<Suggestion>> obtenerGuias();
}
