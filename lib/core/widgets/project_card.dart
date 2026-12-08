import 'package:flutter/material.dart';

import '../../models/project_model.dart';
import '../core_theme.dart';
import 'stored_image.dart';
import 'tech_chip.dart';

/// Tarjeta de proyecto para listas: portada, nombre, fecha y tecnologías.
class ProjectCard extends StatelessWidget {
  final Project proyecto;
  final VoidCallback onTap;
  final int maxTecnologias;

  const ProjectCard({
    super.key,
    required this.proyecto,
    required this.onTap,
    this.maxTecnologias = 3,
  });

  // Tarjeta tocable (InkWell) con la portada a la izquierda y los datos a la
  // derecha. Muestra pocas tecnologías y un "+N" si hay más.
  @override
  Widget build(BuildContext context) {
    final visibles = proyecto.tecnologias.take(maxTecnologias).toList();
    final restantes = proyecto.tecnologias.length - visibles.length;
    return Material(
      color: AppColors.superficie,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md - 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borde),
          ),
          child: Row(
            children: [
              Hero(
                tag: 'proyecto-${proyecto.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: StoredImage(
                    imagenId: proyecto.imagenId,
                    respaldo: proyecto.rutaImagen,
                    width: 64,
                    height: 64,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            proyecto.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textoPrincipal,
                            ),
                          ),
                        ),
                        if (proyecto.destacado)
                          const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.star_rounded,
                              size: 18,
                              color: AppColors.advertencia,
                              semanticLabel: 'Destacado',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${proyecto.fechaTexto} · ${proyecto.tipo.filtro}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in visibles)
                          TechChip(texto: t, compacto: true),
                        if (restantes > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              '+$restantes',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textoSecundario,
                              ),
                            ),
                          ),
                      ],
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
