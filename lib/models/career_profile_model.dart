/// Perfil profesional de referencia (el "objetivo" del estudiante).
class CareerProfile {
  final String id;
  final String nombre;
  final String puesto;
  final String resumen;
  final String icono;
  final String descripcion;
  final List<String> requisitos; // ids de Skill

  const CareerProfile({
    required this.id,
    required this.nombre,
    required this.puesto,
    required this.resumen,
    required this.icono,
    required this.descripcion,
    required this.requisitos,
  });

  // Lee un perfil desde assets/data/profiles.json.
  factory CareerProfile.fromMap(String id, Map<String, dynamic> data) {
    return CareerProfile(
      id: id,
      nombre: data['nombre'] as String? ?? 'Perfil',
      puesto: data['puesto'] as String? ?? data['nombre'] as String? ?? '',
      resumen: data['resumen'] as String? ?? '',
      icono: data['icono'] as String? ?? '',
      descripcion: data['descripcion'] as String? ?? '',
      requisitos: List<String>.from(data['requisitos'] as List? ?? []),
    );
  }
}
