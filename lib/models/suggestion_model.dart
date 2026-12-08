// Sugerencia para mejorar: una guía con pasos para desarrollar una
// habilidad faltante o para agregar evidencia a un proyecto.
class Suggestion {
  final String titulo;
  final String descripcion;
  final List<String> pasos;

  /// Habilidad que ayuda a desarrollar (null si es sobre evidencias).
  final String? habilidadId;

  /// Proyecto al que se refiere, por ejemplo "publica este proyecto".
  final String? proyectoId;

  const Suggestion({
    required this.titulo,
    required this.descripcion,
    this.pasos = const [],
    this.habilidadId,
    this.proyectoId,
  });

  // Si apunta a un proyecto, la sugerencia es sobre evidencias y no sobre habilidades.
  bool get esDeEvidencia => proyectoId != null;

  // Lee una guía desde assets/data/suggestions.json.
  factory Suggestion.fromMap(Map<String, dynamic> data) {
    return Suggestion(
      habilidadId: data['habilidad'] as String?,
      titulo: data['titulo'] as String? ?? '',
      descripcion: data['descripcion'] as String? ?? '',
      pasos: List<String>.from(data['pasos'] as List? ?? []),
    );
  }
}
