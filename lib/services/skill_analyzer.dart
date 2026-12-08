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
  // Umbrales de las reglas: con 2 proyectos una habilidad está demostrada
  // y con 3 o más se considera nivel avanzado.
  static const int proyectosParaDemostrar = 2;
  static const int proyectosParaAvanzado = 3;

  const SkillAnalyzer();

  // Quita espacios y pasa a minúsculas para comparar "Flutter" con "flutter".
  static String _normalizar(String texto) => texto.trim().toLowerCase();

  // ¿Este proyecto respalda esta habilidad? Sí, si el usuario la marcó en el
  // proyecto o si el proyecto usa una de las tecnologías ligadas a ella.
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

  // Evalúa una habilidad: cuenta los proyectos que la respaldan y con ese
  // número decide su estado (demostrada / en desarrollo / por desarrollar),
  // su nivel (básico / intermedio / avanzado) y el avance de la barra.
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
    // Ordena de la habilidad con más proyectos a la de menos; si empatan, por nombre.
    resultado.sort((a, b) {
      final porCantidad = b.proyectos.length.compareTo(a.proyectos.length);
      if (porCantidad != 0) return porCantidad;
      return a.habilidad.nombre.compareTo(b.habilidad.nombre);
    });
    return resultado;
  }

  // Compara al estudiante con su perfil objetivo: evalúa cada requisito del
  // perfil con los proyectos del usuario. El porcentaje lo calcula ProfileComparison.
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
  // Arma la lista de sugerencias. Usa la guía del catálogo si existe para esa
  // habilidad; si no, crea una guía genérica de 3 pasos.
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
    // Además, sugiere agregar evidencia a cada proyecto que no tiene ninguna.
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

  // Guía de respaldo para habilidades que no tienen guía en suggestions.json.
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

  // Junta todo en un solo reporte: habilidades, comparación y sugerencias.
  // main.dart lo vuelve a calcular cada vez que cambian los proyectos o el objetivo.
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
