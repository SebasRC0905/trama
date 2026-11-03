import 'package:flutter_test/flutter_test.dart';

import 'package:trama/models/career_profile_model.dart';
import 'package:trama/models/project_model.dart';
import 'package:trama/models/skill_analysis_model.dart';
import 'package:trama/models/skill_model.dart';
import 'package:trama/models/suggestion_model.dart';
import 'package:trama/services/skill_analyzer.dart';

Project _proyecto(
  String id, {
  List<String> tecnologias = const [],
  List<String> habilidades = const [],
  List<Evidence> evidencias = const [],
}) {
  return Project(
    id: id,
    nombre: 'Proyecto $id',
    descripcion: 'Descripción de prueba',
    fecha: DateTime(2024),
    tipo: ProjectType.universidad,
    rutaImagen: 'assets/images/projects/cover_default.png',
    tecnologias: tecnologias,
    habilidades: habilidades,
    evidencias: evidencias,
  );
}

const _catalogo = [
  Skill(
    id: 'flutter',
    nombre: 'Flutter',
    categoria: SkillCategory.tecnologia,
    tecnologias: ['Flutter'],
  ),
  Skill(
    id: 'bd',
    nombre: 'Bases de datos',
    categoria: SkillCategory.competencia,
    tecnologias: ['MySQL', 'Firestore'],
  ),
  Skill(
    id: 'pruebas',
    nombre: 'Pruebas automatizadas',
    categoria: SkillCategory.competencia,
  ),
  Skill(id: 'ui', nombre: 'UI/UX', categoria: SkillCategory.competencia),
];

const _perfil = CareerProfile(
  id: 'movil',
  nombre: 'Móvil',
  puesto: 'Desarrollador Móvil Jr.',
  resumen: '',
  icono: 'movil',
  descripcion: '',
  requisitos: ['flutter', 'bd', 'pruebas', 'ui'],
);

void main() {
  const analizador = SkillAnalyzer();
  final evidencia = const Evidence(
    tipo: 'enlace',
    titulo: 'Demo',
    valor: 'https://x.dev',
  );

  test('una tecnología respalda la habilidad aunque no esté asociada', () {
    final p = _proyecto('1', tecnologias: ['mysql']);
    expect(analizador.respalda(p, _catalogo[1]), isTrue);
    expect(analizador.respalda(p, _catalogo[0]), isFalse);
  });

  test('el estado y el nivel dependen de cuántos proyectos la respaldan', () {
    final flutter = _catalogo[0];
    final uno = [
      _proyecto('1', tecnologias: ['Flutter']),
    ];
    final dos = [
      ...uno,
      _proyecto('2', tecnologias: ['Flutter']),
    ];
    final tres = [
      ...dos,
      _proyecto('3', tecnologias: ['Flutter']),
    ];

    expect(analizador.evaluar(flutter, []).estado, SkillStatus.porDesarrollar);
    expect(analizador.evaluar(flutter, uno).estado, SkillStatus.enDesarrollo);
    expect(analizador.evaluar(flutter, uno).nivel, SkillLevel.basico);
    expect(analizador.evaluar(flutter, dos).estado, SkillStatus.demostrada);
    expect(analizador.evaluar(flutter, dos).nivel, SkillLevel.intermedio);
    expect(analizador.evaluar(flutter, tres).nivel, SkillLevel.avanzado);
    expect(analizador.evaluar(flutter, tres).progreso, 1);
  });

  test('la preparación suma 1 por demostrada y 0.5 por en desarrollo', () {
    final proyectos = [
      _proyecto(
        '1',
        tecnologias: ['Flutter', 'MySQL'],
        evidencias: [evidencia],
      ),
      _proyecto(
        '2',
        tecnologias: ['Flutter'],
        habilidades: ['ui'],
        evidencias: [evidencia],
      ),
    ];
    final c = analizador.comparar(_perfil, _catalogo, proyectos);

    expect(c.demostradas, 1); // flutter
    expect(c.enDesarrollo, 2); // bd y ui
    expect(c.porDesarrollar, 1); // pruebas
    expect(c.porcentaje, closeTo((1 + 0.5 + 0.5) / 4, 0.001));
    expect(c.porcentajeEntero, 50);
    // Primero las completadas.
    expect(c.requisitos.first.habilidad.id, 'flutter');
  });

  test('sugiere primero lo que falta y avisa de proyectos sin evidencia', () {
    final proyectos = [
      _proyecto(
        '1',
        tecnologias: ['Flutter', 'MySQL'],
        evidencias: [evidencia],
      ),
      _proyecto('2', tecnologias: ['Flutter']),
    ];
    final guias = [
      const Suggestion(
        habilidadId: 'pruebas',
        titulo: 'Guía de pruebas',
        descripcion: '',
      ),
    ];
    final c = analizador.comparar(_perfil, _catalogo, proyectos);
    final sugerencias = analizador.sugerir(c, guias, proyectos);

    // pruebas y ui no tienen proyectos; bd tiene uno.
    expect(sugerencias.map((s) => s.habilidadId).take(3), [
      'pruebas',
      'ui',
      'bd',
    ]);
    expect(sugerencias.first.titulo, 'Guía de pruebas');
    expect(sugerencias.last.proyectoId, '2');
  });

  test(
    'las habilidades incluyen los requisitos del objetivo sin proyectos',
    () {
      final reporte = analizador.generarReporte(
        catalogo: _catalogo,
        proyectos: [
          _proyecto('1', tecnologias: ['Flutter']),
        ],
        guias: const [],
        objetivo: _perfil,
      );
      final ids = reporte.habilidades.map((h) => h.habilidad.id).toSet();
      expect(ids, {'flutter', 'bd', 'pruebas', 'ui'});
      expect(reporte.habilidades.first.habilidad.id, 'flutter');
    },
  );

  test('Project.fromMap y toMap conservan los datos', () {
    final original = _proyecto(
      '1',
      tecnologias: ['Dart'],
      habilidades: ['ui'],
      evidencias: [evidencia],
    );
    final copia = Project.fromMap('1', original.toMap());
    expect(copia.tecnologias, ['Dart']);
    expect(copia.habilidades, ['ui']);
    expect(copia.evidencias.single.valor, 'https://x.dev');
    expect(copia.fechaTexto, 'Enero 2024');
  });
}
