enum SkillCategory { tecnologia, competencia }

class Skill {
  final String id;
  final String nombre;
  final SkillCategory categoria;

  /// Tecnologías que, al aparecer en un proyecto, respaldan esta habilidad.
  /// Ejemplo: "MySQL" o "Firestore" respaldan "Bases de datos".
  final List<String> tecnologias;

  const Skill({
    required this.id,
    required this.nombre,
    required this.categoria,
    this.tecnologias = const [],
  });

  factory Skill.fromMap(String id, Map<String, dynamic> data) {
    return Skill(
      id: id,
      nombre: data['nombre'] as String? ?? id,
      categoria:
          SkillCategory.values.asNameMap()[data['categoria']] ??
          SkillCategory.competencia,
      tecnologias: List<String>.from(data['tecnologias'] as List? ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'categoria': categoria.name,
    'tecnologias': tecnologias,
  };
}
