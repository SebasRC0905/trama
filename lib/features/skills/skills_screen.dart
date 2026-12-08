import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/skill_progress_tile.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/stored_image.dart';
import '../../models/skill_analysis_model.dart';
import '../projects/project_form_screen.dart';
import '../projects/project_details_screen.dart';
import 'comparison_screen.dart';

// Pestaña Mis habilidades: gráfica por estado, acceso a la comparación,
// filtros por estado y la lista de habilidades.
class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  SkillStatus? _filtro; // null = todas

  @override
  Widget build(BuildContext context) {
    final reporte = context.watch<SkillsReport>();
    final visibles = _filtro == null
        ? reporte.habilidades
        : reporte.habilidades.where((h) => h.estado == _filtro).toList();
    final comparacion = reporte.comparacion;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis habilidades')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        children: [
          _Resumen(reporte: reporte),
          if (comparacion != null) ...[
            const SizedBox(height: AppSpacing.md - 4),
            _AccesoComparacion(comparacion: comparacion),
          ],
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip('Todas', null),
                for (final estado in SkillStatus.values)
                  _chip(estado.plural, estado),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.superficie,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borde),
            ),
            child: visibles.isEmpty
                ? const EmptyState(
                    icono: Icons.diamond_outlined,
                    titulo: 'Sin habilidades en esta categoría',
                    mensaje:
                        'Registra proyectos para respaldar más habilidades.',
                  )
                : Column(
                    children: [
                      for (var i = 0; i < visibles.length; i++) ...[
                        if (i > 0) const Divider(),
                        SkillProgressTile(
                          evaluada: visibles[i],
                          onTap: () => _mostrarDetalle(visibles[i]),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Regla: 1 proyecto = en desarrollo (básico) · 2 proyectos = '
            'demostrada (intermedio) · 3 o más = avanzado.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Chip de filtro; estado null significa "Todas".
  Widget _chip(String texto, SkillStatus? estado) {
    final activo = _filtro == estado;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(texto),
        selected: activo,
        showCheckmark: false,
        onSelected: (_) => setState(() => _filtro = estado),
        selectedColor: AppColors.primario,
        backgroundColor: AppColors.superficie,
        side: BorderSide(color: activo ? AppColors.primario : AppColors.borde),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: activo ? Colors.white : AppColors.textoPrincipal,
        ),
      ),
    );
  }

  // Al tocar una habilidad se abre su detalle en una hoja inferior.
  void _mostrarDetalle(EvaluatedSkill evaluada) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _DetalleHabilidad(evaluada: evaluada),
    );
  }
}

// Tarjeta con la gráfica de dona y la leyenda de cuántas hay en cada estado.
class _Resumen extends StatelessWidget {
  final SkillsReport reporte;
  const _Resumen({required this.reporte});

  @override
  Widget build(BuildContext context) {
    final total = reporte.habilidades.length;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 4),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borde),
        boxShadow: sombraSuave(),
      ),
      child: Row(
        children: [
          ProgressRing(
            size: 116,
            grosor: 13,
            total: total.toDouble(),
            segmentos: [
              for (final estado in SkillStatus.values)
                RingSegment(
                  reporte.contar(estado).toDouble(),
                  colorDeEstado(estado),
                ),
            ],
            centro: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$total',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textoPrincipal,
                  ),
                ),
                const Text('habilidades', style: TextStyle(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final estado in SkillStatus.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colorDeEstado(estado),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${reporte.contar(estado)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textoPrincipal,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            estado.plural,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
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

// Botón que lleva a la comparación con el perfil objetivo.
class _AccesoComparacion extends StatelessWidget {
  final ProfileComparison comparacion;
  const _AccesoComparacion({required this.comparacion});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primarioClaro,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ComparisonScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md - 2),
          child: Row(
            children: [
              const Icon(
                Icons.track_changes_rounded,
                color: AppColors.primario,
              ),
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Comparar con ${comparacion.perfil.puesto}: ',
                    children: [
                      TextSpan(
                        text: '${comparacion.porcentajeEntero}%',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.primario,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primario,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Hoja inferior con el estado, el nivel y los proyectos que respaldan la habilidad.
class _DetalleHabilidad extends StatelessWidget {
  final EvaluatedSkill evaluada;
  const _DetalleHabilidad({required this.evaluada});

  @override
  Widget build(BuildContext context) {
    final n = evaluada.proyectos.length;
    return SafeArea(
      child: Padding(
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
              evaluada.habilidad.nombre,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                StatusBadge(estado: evaluada.estado),
                const SizedBox(width: AppSpacing.md - 4),
                Text('Nivel ${evaluada.nivel.etiqueta.toLowerCase()}'),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              n == 0
                  ? 'Todavía ningún proyecto respalda esta habilidad.'
                  : 'Respaldada por $n ${n == 1 ? 'proyecto' : 'proyectos'} '
                        'con ${evaluada.evidencias} '
                        '${evaluada.evidencias == 1 ? 'evidencia' : 'evidencias'}.',
            ),
            const SizedBox(height: AppSpacing.md),
            if (n == 0)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    final navigator = Navigator.of(context)..pop();
                    navigator.push(
                      MaterialPageRoute(
                        builder: (context) => ProjectFormScreen(
                          habilidadSugerida: evaluada.habilidad.id,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Registrar un proyecto'),
                ),
              )
            else
              for (final p in evaluada.proyectos)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: StoredImage(
                      imagenId: p.imagenId,
                      respaldo: p.rutaImagen,
                      width: 44,
                      height: 44,
                    ),
                  ),
                  title: Text(
                    p.nombre,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(p.fechaTexto),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    final navigator = Navigator.of(context)..pop();
                    navigator.push(
                      MaterialPageRoute(
                        builder: (context) => ProjectDetailsScreen(proyecto: p),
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
