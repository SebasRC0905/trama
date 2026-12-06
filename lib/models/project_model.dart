enum ProjectType { universidad, personal }

extension ProjectTypeTexto on ProjectType {
  String get etiqueta => switch (this) {
    ProjectType.universidad => 'Proyecto universitario',
    ProjectType.personal => 'Proyecto personal',
  };

  // Texto corto que usan los chips de filtro de "Mis proyectos".
  String get filtro => switch (this) {
    ProjectType.universidad => 'Universidad',
    ProjectType.personal => 'Personales',
  };
}

class Evidence {
  final String tipo; // repositorio, enlace, captura, documento
  final String titulo;
  final String valor; // URL o nombre del archivo

  /// Imagen subida a la base de datos (solo en capturas).
  final String? archivoId;

  const Evidence({
    required this.tipo,
    required this.titulo,
    required this.valor,
    this.archivoId,
  });

  bool get esEnlace => valor.startsWith('http');
  bool get tieneImagen => archivoId != null;

  // Dos evidencias con los mismos datos son la misma (sirve para quitarla de
  // una lista recién leída de Firestore).
  @override
  bool operator ==(Object other) =>
      other is Evidence &&
      other.tipo == tipo &&
      other.titulo == titulo &&
      other.valor == valor &&
      other.archivoId == archivoId;

  @override
  int get hashCode => Object.hash(tipo, titulo, valor, archivoId);

  factory Evidence.fromMap(Map<String, dynamic> data) {
    return Evidence(
      tipo: data['tipo'] as String? ?? 'documento',
      titulo: data['titulo'] as String? ?? 'Evidencia',
      valor: data['valor'] as String? ?? '',
      archivoId: data['archivoId'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'tipo': tipo,
    'titulo': titulo,
    'valor': valor,
    'archivoId': archivoId,
  };
}

class Project {
  final String id;
  final String nombre;
  final String descripcion;
  final String aportacion;
  final DateTime fecha;
  final ProjectType tipo;
  final String rutaImagen; // portada por defecto (asset)
  final String? imagenId; // portada subida por el usuario
  final String enlace;
  final List<String> tecnologias;
  final List<String> habilidades; // ids de Skill
  final List<Evidence> evidencias;
  final bool destacado;

  const Project({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.fecha,
    required this.tipo,
    required this.rutaImagen,
    this.imagenId,
    this.aportacion = '',
    this.enlace = '',
    this.tecnologias = const [],
    this.habilidades = const [],
    this.evidencias = const [],
    this.destacado = false,
  });

  static const _meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  String get fechaTexto => formatearFecha(fecha);

  /// "Marzo 2024".
  static String formatearFecha(DateTime fecha) =>
      '${_meses[fecha.month - 1]} ${fecha.year}';

  /// Portada por defecto para los proyectos que registra el usuario,
  /// elegida según las tecnologías que capturó.
  static String portadaPara(List<String> tecnologias) {
    final t = tecnologias.map((e) => e.toLowerCase()).toSet();
    bool usa(List<String> opciones) => opciones.any(t.contains);
    const carpeta = 'assets/images/projects';
    if (usa(['flutter', 'dart', 'android', 'kotlin', 'swift'])) {
      return '$carpeta/cover_movil.png';
    }
    if (usa(['html', 'css', 'javascript', 'react', 'typescript'])) {
      return '$carpeta/cover_web.png';
    }
    if (usa(['python', 'pandas', 'matplotlib', 'power bi', 'sql'])) {
      return '$carpeta/cover_datos.png';
    }
    if (usa(['java', 'node.js', 'express', 'mysql', 'postgresql'])) {
      return '$carpeta/cover_backend.png';
    }
    return '$carpeta/cover_default.png';
  }

  /// Copia con cambios. [quitarImagen] borra la portada subida.
  Project copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? aportacion,
    DateTime? fecha,
    ProjectType? tipo,
    String? rutaImagen,
    String? imagenId,
    bool quitarImagen = false,
    String? enlace,
    List<String>? tecnologias,
    List<String>? habilidades,
    List<Evidence>? evidencias,
    bool? destacado,
  }) {
    return Project(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      aportacion: aportacion ?? this.aportacion,
      fecha: fecha ?? this.fecha,
      tipo: tipo ?? this.tipo,
      rutaImagen: rutaImagen ?? this.rutaImagen,
      imagenId: quitarImagen ? null : (imagenId ?? this.imagenId),
      enlace: enlace ?? this.enlace,
      tecnologias: tecnologias ?? this.tecnologias,
      habilidades: habilidades ?? this.habilidades,
      evidencias: evidencias ?? this.evidencias,
      destacado: destacado ?? this.destacado,
    );
  }

  // Formato del documento en Firestore: usuarios/{uid}/proyectos/{id}.
  factory Project.fromMap(String id, Map<String, dynamic> data) {
    return Project(
      id: id,
      nombre: data['nombre'] as String? ?? 'Sin nombre',
      descripcion: data['descripcion'] as String? ?? '',
      aportacion: data['aportacion'] as String? ?? '',
      fecha:
          DateTime.tryParse(data['fecha'] as String? ?? '') ?? DateTime(2024),
      tipo:
          ProjectType.values.asNameMap()[data['tipo']] ?? ProjectType.personal,
      rutaImagen:
          data['rutaImagen'] as String? ??
          'assets/images/projects/cover_default.png',
      imagenId: data['imagenId'] as String?,
      enlace: data['enlace'] as String? ?? '',
      tecnologias: List<String>.from(data['tecnologias'] as List? ?? []),
      habilidades: List<String>.from(data['habilidades'] as List? ?? []),
      evidencias: (data['evidencias'] as List? ?? [])
          .map((e) => Evidence.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      destacado: data['destacado'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'aportacion': aportacion,
    'fecha': fecha.toIso8601String().substring(0, 10),
    'tipo': tipo.name,
    'rutaImagen': rutaImagen,
    'imagenId': imagenId,
    'enlace': enlace,
    'tecnologias': tecnologias,
    'habilidades': habilidades,
    'evidencias': evidencias.map((e) => e.toMap()).toList(),
    'destacado': destacado,
  };
}
