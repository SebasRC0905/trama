import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/skill_analysis_model.dart';
import '../../models/suggestion_model.dart';
import '../../providers/projects_provider.dart';
import '../projects/project_form_screen.dart';
import '../projects/project_details_screen.dart';

// Lista de sugerencias que genera SkillAnalyzer para lo que falta.
class SuggestionsScreen extends StatelessWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reporte = context.watch<SkillsReport>();
    final sugerencias = reporte.sugerencias;
    final estados = {
      for (final r in reporte.comparacion?.requisitos ?? <EvaluatedSkill>[])
        r.habilidad.id: r.estado,
    };

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          Text(
            'Sugerencias para tu desarrollo',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Basadas en las habilidades que te faltan o puedes fortalecer.',
          ),
          const SizedBox(height: AppSpacing.lg),
          if (sugerencias.isEmpty)
            const EmptyState(
              icono: Icons.emoji_events_rounded,
              titulo: '¡Vas muy bien!',
              mensaje:
                  'Cubres todos los requisitos de tu objetivo y tus proyectos '
                  'tienen evidencias.',
            )
          else
            for (final s in sugerencias)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md - 4),
                child: _TarjetaSugerencia(
                  sugerencia: s,
                  estado: s.habilidadId == null ? null : estados[s.habilidadId],
                ),
              ),
        ],
      ),
    );
  }
}

// Tarjeta de una sugerencia con su estado y el botón Ver guía.
class _TarjetaSugerencia extends StatelessWidget {
  final Suggestion sugerencia;
  final SkillStatus? estado;

  const _TarjetaSugerencia({required this.sugerencia, this.estado});

  IconData get _icono {
    if (sugerencia.esDeEvidencia) return Icons.cloud_upload_outlined;
    return estado == SkillStatus.enDesarrollo
        ? Icons.trending_up_rounded
        : Icons.flag_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarioClaro,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(_icono, color: AppColors.primario),
              ),
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sugerencia.titulo,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sugerencia.descripcion,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md - 4),
          Row(
            children: [
              Expanded(
                child: estado != null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: StatusBadge(
                          estado: estado!,
                          comoRequisito: true,
                        ),
                      )
                    : Text(
                        sugerencia.esDeEvidencia ? 'Evidencia pendiente' : '',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.advertencia,
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.tonal(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (context) => _Guia(sugerencia: sugerencia),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarioClaro,
                  foregroundColor: AppColors.primario,
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
                child: const Text('Ver guía'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Hoja inferior con los pasos de la guía y el botón Registrar un proyecto,
// que abre el formulario con la habilidad ya marcada.
class _Guia extends StatelessWidget {
  final Suggestion sugerencia;
  const _Guia({required this.sugerencia});

  @override
  Widget build(BuildContext context) {
    final proyecto = sugerencia.proyectoId == null
        ? null
        : context.read<ProjectsProvider>().buscarPorId(sugerencia.proyectoId!);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sugerencia.titulo,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(sugerencia.descripcion),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < sugerencia.pasos.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md - 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: AppColors.primario,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md - 4),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          sugerencia.pasos[i],
                          style: const TextStyle(
                            height: 1.4,
                            color: AppColors.textoPrincipal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            if (proyecto != null)
              PrimaryButton(
                texto: 'Ir al proyecto',
                icono: Icons.folder_open_rounded,
                onPressed: () {
                  final navigator = Navigator.of(context)..pop();
                  navigator.push(
                    MaterialPageRoute(
                      builder: (context) =>
                          ProjectDetailsScreen(proyecto: proyecto),
                    ),
                  );
                },
              )
            else if (sugerencia.habilidadId != null)
              PrimaryButton(
                texto: 'Registrar un proyecto',
                icono: Icons.add_rounded,
                onPressed: () {
                  final navigator = Navigator.of(context)..pop();
                  navigator.push(
                    MaterialPageRoute(
                      builder: (context) => ProjectFormScreen(
                        habilidadSugerida: sugerencia.habilidadId,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
