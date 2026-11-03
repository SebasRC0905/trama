class AppUser {
  final String id;
  final String nombre;
  final String carrera;
  final String rutaAvatar;

  const AppUser({
    required this.id,
    required this.nombre,
    required this.carrera,
    this.rutaAvatar = 'assets/images/avatar.png',
  });

  String get primerNombre => nombre.trim().split(' ').first;

  AppUser copyWith({String? nombre, String? carrera}) {
    return AppUser(
      id: id,
      nombre: nombre ?? this.nombre,
      carrera: carrera ?? this.carrera,
      rutaAvatar: rutaAvatar,
    );
  }

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      nombre: data['nombre'] as String? ?? 'Estudiante',
      carrera: data['carrera'] as String? ?? '',
      rutaAvatar: data['rutaAvatar'] as String? ?? 'assets/images/avatar.png',
    );
  }
}
