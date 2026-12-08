/// Datos del estudiante guardados en `usuarios/{uid}`.
class AppUser {
  static const avatarPorDefecto = 'assets/images/avatar.png';

  final String id;
  final String nombre;
  final String carrera;
  final String correo;
  final String? objetivoId; // id de CareerProfile
  final String? fotoId; // imagen subida por el usuario

  const AppUser({
    required this.id,
    required this.nombre,
    required this.carrera,
    this.correo = '',
    this.objetivoId,
    this.fotoId,
  });

  // Primer nombre para el saludo "Hola, Ana" de la pantalla de inicio.
  String get primerNombre => nombre.trim().split(' ').first;

  // Copia del usuario con algunos datos cambiados (al editar el perfil).
  AppUser copyWith({
    String? nombre,
    String? carrera,
    String? objetivoId,
    String? fotoId,
  }) {
    return AppUser(
      id: id,
      nombre: nombre ?? this.nombre,
      carrera: carrera ?? this.carrera,
      correo: correo,
      objetivoId: objetivoId ?? this.objetivoId,
      fotoId: fotoId ?? this.fotoId,
    );
  }

  // Lee el usuario desde Firestore con valores por defecto si falta algo.
  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      nombre: data['nombre'] as String? ?? 'Estudiante',
      carrera: data['carrera'] as String? ?? '',
      correo: data['correo'] as String? ?? '',
      objetivoId: data['objetivoId'] as String?,
      fotoId: data['fotoId'] as String?,
    );
  }

  // Convierte el usuario en un mapa para guardarlo en Firestore.
  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'carrera': carrera,
    'correo': correo,
    'objetivoId': objetivoId,
    'fotoId': fotoId,
  };
}
