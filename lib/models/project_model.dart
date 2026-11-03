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
  final String valor;

  const Evidence({
    required this.tipo,
    required this.titulo,
    required this.valor,
  });

  bool get esEnlace => valor.startsWith('http');

  factory Evidence.fromMap(Map<String, dynamic> data) {
    return Evidence(
      tipo: data['tipo'] as String? ?? 'documento',
      titulo: data['titulo'] as String? ?? 'Evidencia',
      valor: data['valor'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'tipo': tipo,
    'titulo': titulo,
    'valor': valor,
  };
}

class Project {
  final String id;
  final String nombre;
  final String descripcion;
  final String aportacion;
  final DateTime fecha;
  final ProjectType tipo;
  final String rutaImagen;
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

  String get fechaTexto => '${_meses[fecha.month - 1]} ${fecha.year}';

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

  Project copyWith({bool? destacado, List<Evidence>? evidencias}) {
    return Project(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      aportacion: aportacion,
      fecha: fecha,
      tipo: tipo,
      rutaImagen: rutaImagen,
      enlace: enlace,
      tecnologias: tecnologias,
      habilidades: habilidades,
      evidencias: evidencias ?? this.evidencias,
      destacado: destacado ?? this.destacado,
    );
  }

  // Mismo formato que tendrá el documento en Firestore (Etapa 2).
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
    'enlace': enlace,
    'tecnologias': tecnologias,
    'habilidades': habilidades,
    'evidencias': evidencias.map((e) => e.toMap()).toList(),
    'destacado': destacado,
  };
}
