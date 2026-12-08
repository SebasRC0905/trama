import 'package:flutter/material.dart';

import '../../models/skill_analysis_model.dart';
import '../core_theme.dart';
import 'status_badge.dart';

/// Fila de "Mis habilidades": nombre, barra de progreso y nivel.
class SkillProgressTile extends StatelessWidget {
  final EvaluatedSkill evaluada;
  final VoidCallback? onTap;

  const SkillProgressTile({super.key, required this.evaluada, this.onTap});

  // Fila con el nombre de la habilidad, cuántos proyectos la respaldan,
  // la barra de avance y el nivel con su color.
  @override
  Widget build(BuildContext context) {
    final color = colorDeEstado(evaluada.estado);
    final n = evaluada.proyectos.length;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md - 4,
          horizontal: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    evaluada.habilidad.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                  Text(
                    n == 0
                        ? 'Sin proyectos'
                        : '$n ${n == 1 ? 'proyecto' : 'proyectos'}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: evaluada.progreso),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, valor, _) => LinearProgressIndicator(
                    value: valor,
                    minHeight: 7,
                    color: color,
                    backgroundColor: AppColors.primarioClaro,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 86,
              child: Text(
                evaluada.nivel.etiqueta,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
