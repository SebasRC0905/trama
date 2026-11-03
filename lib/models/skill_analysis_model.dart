import 'career_profile_model.dart';
import 'project_model.dart';
import 'skill_model.dart';
import 'suggestion_model.dart';

enum SkillStatus { demostrada, enDesarrollo, porDesarrollar }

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

class ProfileComparison {
  final CareerProfile perfil;
  final List<EvaluatedSkill> requisitos;

  const ProfileComparison({required this.perfil, required this.requisitos});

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

  int get porcentajeEntero => (porcentaje * 100).round();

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

  int contar(SkillStatus estado) =>
      habilidades.where((h) => h.estado == estado).length;
}
