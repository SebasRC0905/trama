import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/project_card.dart';
import '../../core/widgets/section_title.dart';
import '../../models/skill_analysis_model.dart';
import '../../models/suggestion_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../onboarding/profile_selection_screen.dart';
import '../projects/project_details_screen.dart';
import '../skills/comparison_screen.dart';
import '../skills/suggestions_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onIrA;

  const HomeScreen({super.key, required this.onIrA});

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<ProfileProvider>();
    final proyectos = context.watch<ProjectsProvider>();
    final reporte = context.watch<SkillsReport>();
    final usuario = perfil.usuario;
    final destacados = proyectos.destacados.isNotEmpty
        ? proyectos.destacados
        : proyectos.proyectos.take(2).toList();
    final evidencias = proyectos.proyectos.fold(
      0,
      (total, p) => total + p.evidencias.length,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primarioClaro,
                  backgroundImage: AssetImage(
                    usuario?.rutaAvatar ?? 'assets/images/avatar.png',
                  ),
                ),
                const SizedBox(width: AppSpacing.md - 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, ${usuario?.primerNombre ?? 'estudiante'}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Text('Demuestra lo que sabes hacer'),
                    ],
                  ),
                ),
                Image.asset('assets/images/trama_logo.png', width: 38),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _TarjetaPreparacion(comparacion: reporte.comparacion),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _Dato(
                    icono: Icons.folder_rounded,
                    valor: '${proyectos.cantidad}',
                    etiqueta: 'Proyectos',
                    onTap: () => onIrA(1),
                  ),
                ),
                const SizedBox(width: AppSpacing.md - 4),
                Expanded(
                  child: _Dato(
                    icono: Icons.verified_rounded,
                    valor: '${reporte.contar(SkillStatus.demostrada)}',
                    etiqueta: 'Demostradas',
                    onTap: () => onIrA(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.md - 4),
                Expanded(
                  child: _Dato(
                    icono: Icons.attach_file_rounded,
                    valor: '$evidencias',
                    etiqueta: 'Evidencias',
                    onTap: () => onIrA(1),
                  ),
                ),
              ],
            ),
            if (reporte.sugerencias.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              SectionTitle(
                texto: 'Tu siguiente paso',
                accion: 'Ver todas',
                onAccion: () => _abrirSugerencias(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              _SugerenciaRapida(
                sugerencia: reporte.sugerencias.first,
                onTap: () => _abrirSugerencias(context),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            SectionTitle(
              texto: proyectos.destacados.isNotEmpty
                  ? 'Proyectos destacados'
                  : 'Proyectos recientes',
              accion: 'Ver todos',
              onAccion: () => onIrA(1),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final proyecto in destacados)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md - 4),
                child: ProjectCard(
                  proyecto: proyecto,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProjectDetailsScreen(proyecto: proyecto),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            const _NotaEtapa(),
          ],
        ),
      ),
    );
  }

  void _abrirSugerencias(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SuggestionsScreen()),
    );
  }
}

class _TarjetaPreparacion extends StatelessWidget {
  final ProfileComparison? comparacion;
  const _TarjetaPreparacion({required this.comparacion});

  @override
  Widget build(BuildContext context) {
    final c = comparacion;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primario, Color(0xFF7C3AED)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primario.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: c == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aún no eliges un objetivo profesional',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _BotonBlanco(
                  texto: 'Elegir objetivo',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const ProfileSelectionScreen(desdeOnboarding: false),
                    ),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                ProgressRing(
                  size: 92,
                  grosor: 10,
                  pista: Colors.white.withValues(alpha: 0.2),
                  segmentos: [RingSegment(c.porcentaje, Colors.white)],
                  centro: Text(
                    '${c.porcentajeEntero}%',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tu preparación para',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      Text(
                        c.perfil.puesto,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${c.demostradas} demostradas · ${c.enDesarrollo} en desarrollo',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                      _BotonBlanco(
                        texto: 'Ver comparación',
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ComparisonScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _BotonBlanco extends StatelessWidget {
  final String texto;
  final VoidCallback onPressed;
  const _BotonBlanco({required this.texto, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primario,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(texto, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward_rounded, size: 16),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;
  final VoidCallback onTap;

  const _Dato({
    required this.icono,
    required this.valor,
    required this.etiqueta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.superficie,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md - 2,
            horizontal: AppSpacing.md - 4,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borde),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, size: 20, color: AppColors.primario),
              const SizedBox(height: AppSpacing.sm),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textoPrincipal,
                ),
              ),
              Text(
                etiqueta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SugerenciaRapida extends StatelessWidget {
  final Suggestion sugerencia;
  final VoidCallback onTap;
  const _SugerenciaRapida({required this.sugerencia, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.superficie,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md - 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borde),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.advertencia.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  color: AppColors.advertencia,
                ),
              ),
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sugerencia.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sugerencia.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textoSecundario,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotaEtapa extends StatelessWidget {
  const _NotaEtapa();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md - 4),
      decoration: BoxDecoration(
        color: AppColors.primarioClaro,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primario),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Etapa 1: los proyectos son ejemplos y los cambios se guardan '
              'localmente mientras la app está abierta.',
              style: TextStyle(fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
