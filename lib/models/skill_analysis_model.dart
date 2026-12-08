import 'career_profile_model.dart';
import 'project_model.dart';
import 'skill_model.dart';
import 'suggestion_model.dart';

// Estado de una habilidad según cuántos proyectos la respaldan:
// 0 proyectos = por desarrollar, 1 = en desarrollo, 2 o más = demostrada.
enum SkillStatus { demostrada, enDesarrollo, porDesarrollar }

// Textos de cada estado y los puntos que aporta al porcentaje de preparación.
extension SkillStatusTexto on SkillStatus {
  String get etiqueta => switch (this) {
    SkillStatus.demostrada => 'Demostrada',
    SkillStatus.enDesarrollo => 'En desarrollo',
    SkillStatus.porDesarrollar => 'Por desarrollar',
  };

  // Para leyendas y filtros: "12 Demostradas".
  String get plural => switch (this) {
    SkillStatus.demostrada => 'Demostradas',
    SkillStatus.enDesarrollo => 'En desarrollo',
    SkillStatus.porDesarrollar => 'Por desarrollar',
  };

  // En la comparación con el perfil un requisito demostrado está "Completado".
  String get etiquetaRequisito =>
      this == SkillStatus.demostrada ? 'Completada' : etiqueta;

  /// Puntos que aporta al porcentaje de preparación.
  double get puntos => switch (this) {
    SkillStatus.demostrada => 1,
    SkillStatus.enDesarrollo => 0.5,
    SkillStatus.porDesarrollar => 0,
  };
}

// Nivel que se muestra en "Mis habilidades": 0, 1, 2 o 3+ proyectos.
enum SkillLevel { sinEvidencia, basico, intermedio, avanzado }

extension SkillLevelTexto on SkillLevel {
  String get etiqueta => switch (this) {
    SkillLevel.sinEvidencia => 'Sin evidencia',
    SkillLevel.basico => 'Básico',
    SkillLevel.intermedio => 'Intermedio',
    SkillLevel.avanzado => 'Avanzado',
  };
}

/// Una habilidad junto con los proyectos que la respaldan.
class EvaluatedSkill {
  final Skill habilidad;
  final List<Project> proyectos;
  final SkillStatus estado;
  final SkillLevel nivel;

  /// Valor de 0 a 1 para las barras de progreso.
  final double progreso;

  const EvaluatedSkill({
    required this.habilidad,
    required this.proyectos,
    required this.estado,
    required this.nivel,
    required this.progreso,
  });

  int get evidencias =>
      proyectos.fold(0, (total, p) => total + p.evidencias.length);
}

// Resultado de comparar las habilidades del estudiante con los requisitos
// de su perfil objetivo. Aquí se calcula el porcentaje de preparación.
class ProfileComparison {
  final CareerProfile perfil;
  final List<EvaluatedSkill> requisitos;

  const ProfileComparison({required this.perfil, required this.requisitos});

  // Cuenta cuántos requisitos tienen cierto estado (para los resúmenes).
  int contar(SkillStatus estado) =>
      requisitos.where((r) => r.estado == estado).length;

  int get demostradas => contar(SkillStatus.demostrada);
  int get enDesarrollo => contar(SkillStatus.enDesarrollo);
  int get porDesarrollar => contar(SkillStatus.porDesarrollar);

  /// (demostradas × 1 + en desarrollo × 0.5) / requisitos del perfil.
  double get porcentaje {
    if (requisitos.isEmpty) return 0;
    final puntos = requisitos.fold<double>(0, (t, r) => t + r.estado.puntos);
    return puntos / requisitos.length;
  }

  // El porcentaje como entero, por ejemplo 0.65 se muestra como 65 %.
  int get porcentajeEntero => (porcentaje * 100).round();

  // Requisitos que todavía no están demostrados; de aquí salen las sugerencias.
  List<EvaluatedSkill> get faltantes =>
      requisitos.where((r) => r.estado != SkillStatus.demostrada).toList();
}

/// Resultado completo que consumen las pantallas: habilidades del usuario,
/// comparación con su objetivo y sugerencias.
class SkillsReport {
  final List<EvaluatedSkill> habilidades;
  final ProfileComparison? comparacion;
  final List<Suggestion> sugerencias;

  const SkillsReport({
    this.habilidades = const [],
    this.comparacion,
    this.sugerencias = const [],
  });

  // Cuenta las habilidades del estudiante por estado (gráfica de Mis habilidades).
  int contar(SkillStatus estado) =>
      habilidades.where((h) => h.estado == estado).length;
}
