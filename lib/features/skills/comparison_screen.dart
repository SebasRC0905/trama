import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/skill_analysis_model.dart';
import '../onboarding/profile_selection_screen.dart';
import 'suggestions_screen.dart';

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key});

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  int _pestana = 0; // 0 = Resumen, 1 = Habilidades

  @override
  Widget build(BuildContext context) {
    final comparacion = context.watch<SkillsReport>().comparacion;

    return Scaffold(
      appBar: AppBar(),
      body: comparacion == null
          ? EmptyState(
              icono: Icons.track_changes_rounded,
              titulo: 'Elige un objetivo profesional',
              mensaje: 'Así podremos comparar tus habilidades con un perfil.',
              accion: OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const ProfileSelectionScreen(desdeOnboarding: false),
                  ),
                ),
                child: const Text('Elegir objetivo'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                Text(
                  'Tu preparación para\n${comparacion.perfil.puesto}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                _Pestanas(
                  indice: _pestana,
                  opciones: const ['Resumen', 'Habilidades'],
                  onChanged: (i) => setState(() => _pestana = i),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_pestana == 0)
                  _VistaResumen(comparacion: comparacion)
                else
                  _VistaHabilidades(comparacion: comparacion),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  texto: 'Ver sugerencias de mejora',
                  icono: Icons.lightbulb_outline_rounded,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SuggestionsScreen(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Pestanas extends StatelessWidget {
  final int indice;
  final List<String> opciones;
  final ValueChanged<int> onChanged;

  const _Pestanas({
    required this.indice,
    required this.opciones,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.primarioClaro,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          for (var i = 0; i < opciones.length; i++)
            Expanded(
              child: Semantics(
                selected: i == indice,
                button: true,
                child: GestureDetector(
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: i == indice
                          ? AppColors.primario
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      opciones[i],
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: i == indice ? Colors.white : AppColors.primario,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VistaResumen extends StatelessWidget {
  final ProfileComparison comparacion;
  const _VistaResumen({required this.comparacion});

  @override
  Widget build(BuildContext context) {
    final c = comparacion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          decoration: BoxDecoration(
            color: AppColors.superficie,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.borde),
            boxShadow: sombraSuave(),
          ),
          child: Row(
            children: [
              ProgressRing(
                size: 104,
                grosor: 11,
                segmentos: [RingSegment(c.porcentaje, AppColors.exito)],
                centro: Text(
                  '${c.porcentajeEntero}%',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textoPrincipal,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preparación general',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Tienes ${c.demostradas} de ${c.requisitos.length} '
                      'habilidades del perfil demostradas y '
                      '${c.enDesarrollo} en desarrollo.',
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Habilidades del perfil',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md - 2),
          decoration: BoxDecoration(
            color: AppColors.superficie,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borde),
          ),
          child: Column(
            children: [
              for (var i = 0; i < c.requisitos.length; i++) ...[
                if (i > 0) const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.requisitos[i].habilidad.nombre,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textoPrincipal,
                          ),
                        ),
                      ),
                      StatusBadge(
                        estado: c.requisitos[i].estado,
                        comoRequisito: true,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _ComoSeCalcula(),
      ],
    );
  }
}

class _VistaHabilidades extends StatelessWidget {
  final ProfileComparison comparacion;
  const _VistaHabilidades({required this.comparacion});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final estado in SkillStatus.values) ...[
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(
                  iconoDeEstado(estado),
                  size: 18,
                  color: colorDeEstado(estado),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${estado.etiquetaRequisito} (${comparacion.contar(estado)})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          if (comparacion.contar(estado) == 0)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text('Ninguna por ahora.'),
            ),
          for (final r in comparacion.requisitos.where(
            (r) => r.estado == estado,
          ))
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md - 4),
              decoration: BoxDecoration(
                color: AppColors.superficie,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border(
                  left: BorderSide(color: colorDeEstado(estado), width: 4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.habilidad.nombre,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    r.proyectos.isEmpty
                        ? 'Sin proyectos que la respalden todavía.'
                        : r.proyectos.map((p) => p.nombre).join(' · '),
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _ComoSeCalcula extends StatelessWidget {
  const _ComoSeCalcula();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primarioClaro,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rule_rounded, size: 20, color: AppColors.primario),
              SizedBox(width: AppSpacing.sm),
              Text(
                '¿Cómo se calcula?',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primario,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            '• Completada: 2 o más proyectos la respaldan (1 punto).\n'
            '• En desarrollo: 1 proyecto la respalda (0.5 puntos).\n'
            '• Por desarrollar: ningún proyecto (0 puntos).\n'
            'Preparación = puntos obtenidos ÷ habilidades del perfil.',
            style: TextStyle(fontSize: 12.5, height: 1.6),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Es una guía de autoevaluación, no una certificación ni una '
            'probabilidad de contratación.',
            style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
