import '../models/project_model.dart';
import '../models/skill_analysis_model.dart';
import '../models/user_model.dart';

/// Arma un resumen de texto del portafolio para compartirlo (WhatsApp,
/// correo, LinkedIn...) o copiarlo.
class PortfolioService {
  const PortfolioService();

  // Funcionalidad complementaria "Mi portafolio": construye un texto con los
  // datos del estudiante, su objetivo, sus habilidades y sus proyectos.
  String generarResumen({
    required AppUser usuario,
    required List<Project> proyectos,
    required SkillsReport reporte,
  }) {
    final texto = StringBuffer()..writeln('Portafolio de ${usuario.nombre}');
    if (usuario.carrera.isNotEmpty) texto.writeln(usuario.carrera);
    if (usuario.correo.isNotEmpty) texto.writeln(usuario.correo);

    // Objetivo profesional con su porcentaje de preparación.
    final comparacion = reporte.comparacion;
    if (comparacion != null) {
      texto
        ..writeln()
        ..writeln(
          'Objetivo: ${comparacion.perfil.puesto} '
          '(preparación ${comparacion.porcentajeEntero}%)',
        );
    }

    // Lista de habilidades demostradas y en desarrollo separadas por comas.
    String nombres(SkillStatus estado) => reporte.habilidades
        .where((h) => h.estado == estado)
        .map((h) => h.habilidad.nombre)
        .join(', ');
    final demostradas = nombres(SkillStatus.demostrada);
    final enDesarrollo = nombres(SkillStatus.enDesarrollo);
    if (demostradas.isNotEmpty || enDesarrollo.isNotEmpty) texto.writeln();
    if (demostradas.isNotEmpty) {
      texto.writeln('Habilidades demostradas: $demostradas');
    }
    if (enDesarrollo.isNotEmpty) {
      texto.writeln('Habilidades en desarrollo: $enDesarrollo');
    }

    // Primero los destacados; después el resto, del más reciente al más antiguo.
    final ordenados = [
      ...proyectos.where((p) => p.destacado),
      ...proyectos.where((p) => !p.destacado),
    ];
    if (ordenados.isNotEmpty) {
      texto
        ..writeln()
        ..writeln('Proyectos (${ordenados.length})');
      for (final p in ordenados) {
        final tecnologias = p.tecnologias.isEmpty
            ? ''
            : ' — ${p.tecnologias.join(', ')}';
        texto.writeln(
          '• ${p.nombre}${p.destacado ? ' ★' : ''} (${p.fechaTexto})$tecnologias',
        );
        if (p.aportacion.isNotEmpty) {
          texto.writeln('  Mi aportación: ${p.aportacion}');
        }
        // Enlaces del proyecto y de sus evidencias, sin repetir (por eso es un Set).
        final enlaces = {
          if (p.enlace.isNotEmpty) p.enlace,
          for (final e in p.evidencias)
            if (e.esEnlace) e.valor,
        };
        for (final enlace in enlaces) {
          texto.writeln('  $enlace');
        }
      }
    }

    texto
      ..writeln()
      // Firma final del texto.
      ..write('Generado con Trama · Demuestra lo que sabes hacer');
    return texto.toString();
  }
}
