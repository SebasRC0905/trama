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

  bool get esDeEvidencia => proyectoId != null;

  factory Suggestion.fromMap(Map<String, dynamic> data) {
    return Suggestion(
      habilidadId: data['habilidad'] as String?,
      titulo: data['titulo'] as String? ?? '',
      descripcion: data['descripcion'] as String? ?? '',
      pasos: List<String>.from(data['pasos'] as List? ?? []),
    );
  }
}
