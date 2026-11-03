import '../models/career_profile_model.dart';
import '../models/project_model.dart';
import '../models/skill_analysis_model.dart';
import '../models/skill_model.dart';
import '../models/suggestion_model.dart';

/// Reglas visibles con las que Trama relaciona proyectos y habilidades.
///
/// - Un proyecto respalda una habilidad si la tiene asociada o si usa una de
///   sus tecnologías (por ejemplo, "MySQL" respalda "Bases de datos").
/// - 0 proyectos: por desarrollar · 1 proyecto: en desarrollo ·
///   2 o más proyectos: demostrada.
/// - Nivel: 1 proyecto básico, 2 intermedio, 3 o más avanzado.
/// - Preparación = (demostradas × 1 + en desarrollo × 0.5) / requisitos.
///
/// El resultado es una guía de autoevaluación, no una certificación.
class SkillAnalyzer {
  static const int proyectosParaDemostrar = 2;
  static const int proyectosParaAvanzado = 3;

  const SkillAnalyzer();

  static String _normalizar(String texto) => texto.trim().toLowerCase();

  bool respalda(Project proyecto, Skill habilidad) {
    if (proyecto.habilidades.contains(habilidad.id)) return true;
    final alias = {
      _normalizar(habilidad.nombre),
      ...habilidad.tecnologias.map(_normalizar),
    };
    return proyecto.tecnologias.any((t) => alias.contains(_normalizar(t)));
  }

  /// Habilidades del catálogo que respalda un solo proyecto.
  List<Skill> habilidadesDe(Project proyecto, List<Skill> catalogo) =>
      catalogo.where((h) => respalda(proyecto, h)).toList();

  /// Cuántos requisitos del [perfil] respalda el [proyecto].
  int requisitosQueRespalda(
    Project proyecto,
    CareerProfile perfil,
    List<Skill> catalogo,
  ) {
    final requisitos = perfil.requisitos.toSet();
    return habilidadesDe(
      proyecto,
      catalogo,
    ).where((h) => requisitos.contains(h.id)).length;
  }

  EvaluatedSkill evaluar(Skill habilidad, List<Project> proyectos) {
    final respaldos = proyectos.where((p) => respalda(p, habilidad)).toList();
    final n = respaldos.length;
    final estado = n >= proyectosParaDemostrar
        ? SkillStatus.demostrada
        : n == 1
        ? SkillStatus.enDesarrollo
        : SkillStatus.porDesarrollar;
    final nivel = n >= proyectosParaAvanzado
        ? SkillLevel.avanzado
        : n == 2
        ? SkillLevel.intermedio
        : n == 1
        ? SkillLevel.basico
        : SkillLevel.sinEvidencia;
    return EvaluatedSkill(
      habilidad: habilidad,
      proyectos: respaldos,
      estado: estado,
      nivel: nivel,
      progreso: (n / proyectosParaAvanzado).clamp(0.0, 1.0),
    );
  }

  /// Habilidades respaldadas por al menos un proyecto, más las que se
  /// indiquen en [incluir] (los requisitos del objetivo profesional).
  List<EvaluatedSkill> evaluarHabilidades(
    List<Skill> catalogo,
    List<Project> proyectos, {
    Iterable<String> incluir = const [],
  }) {
    final obligatorias = incluir.toSet();
    final resultado = catalogo
        .map((h) => evaluar(h, proyectos))
        .where(
          (e) =>
              e.proyectos.isNotEmpty || obligatorias.contains(e.habilidad.id),
        )
        .toList();
    resultado.sort((a, b) {
      final porCantidad = b.proyectos.length.compareTo(a.proyectos.length);
      if (porCantidad != 0) return porCantidad;
      return a.habilidad.nombre.compareTo(b.habilidad.nombre);
    });
    return resultado;
  }

  ProfileComparison comparar(
    CareerProfile perfil,
    List<Skill> catalogo,
    List<Project> proyectos,
  ) {
    final porId = {for (final h in catalogo) h.id: h};
    final requisitos = perfil.requisitos
        .map((id) => porId[id])
        .whereType<Skill>()
        .map((h) => evaluar(h, proyectos))
        .toList();
    // Completadas primero; dentro de cada estado se respeta el orden del perfil.
    final orden = {
      for (var i = 0; i < requisitos.length; i++) requisitos[i].habilidad.id: i,
    };
    requisitos.sort((a, b) {
      final porEstado = a.estado.index.compareTo(b.estado.index);
      if (porEstado != 0) return porEstado;
      return orden[a.habilidad.id]!.compareTo(orden[b.habilidad.id]!);
    });
    return ProfileComparison(perfil: perfil, requisitos: requisitos);
  }

  /// Sugerencias para los requisitos que faltan (primero los que no tienen
  /// ningún proyecto) y para los proyectos que todavía no tienen evidencias.
  List<Suggestion> sugerir(
    ProfileComparison? comparacion,
    List<Suggestion> guias,
    List<Project> proyectos,
  ) {
    final resultado = <Suggestion>[];
    if (comparacion != null) {
      final faltantes = comparacion.faltantes;
      final ordenados = [
        ...faltantes.where((r) => r.estado == SkillStatus.porDesarrollar),
        ...faltantes.where((r) => r.estado == SkillStatus.enDesarrollo),
      ];
      for (final requisito in ordenados) {
        final id = requisito.habilidad.id;
        final guia = guias.where((g) => g.habilidadId == id).firstOrNull;
        resultado.add(guia ?? _guiaGenerica(requisito));
      }
    }
    for (final proyecto in proyectos.where((p) => p.evidencias.isEmpty)) {
      resultado.add(
        Suggestion(
          proyectoId: proyecto.id,
          titulo: 'Publica tu proyecto',
          descripcion:
              'Comparte "${proyecto.nombre}" en GitHub o agrega una captura '
              'para respaldarlo con evidencia.',
          pasos: const [
            'Sube el código a un repositorio público con un README.',
            'Toma capturas de las pantallas o funciones principales.',
            'Vuelve a Trama y agrega el enlace como evidencia del proyecto.',
          ],
        ),
      );
    }
    return resultado;
  }

  Suggestion _guiaGenerica(EvaluatedSkill requisito) {
    final nombre = requisito.habilidad.nombre;
    final tieneUno = requisito.estado == SkillStatus.enDesarrollo;
    return Suggestion(
      habilidadId: requisito.habilidad.id,
      titulo: nombre,
      descripcion: tieneUno
          ? 'Ya tienes un proyecto con $nombre. Registra otro para demostrarla.'
          : 'Aún no tienes proyectos con $nombre. Empieza con uno pequeño.',
      pasos: [
        'Busca un ejercicio o proyecto corto donde apliques $nombre.',
        'Documenta tu aportación y guarda al menos una evidencia.',
        'Regístralo en Trama asociando la habilidad "$nombre".',
      ],
    );
  }

  SkillsReport generarReporte({
    required List<Skill> catalogo,
    required List<Project> proyectos,
    required List<Suggestion> guias,
    CareerProfile? objetivo,
  }) {
    final comparacion = objetivo == null
        ? null
        : comparar(objetivo, catalogo, proyectos);
    return SkillsReport(
      habilidades: evaluarHabilidades(
        catalogo,
        proyectos,
        incluir: objetivo?.requisitos ?? const [],
      ),
      comparacion: comparacion,
      sugerencias: sugerir(comparacion, guias, proyectos),
    );
  }
}
