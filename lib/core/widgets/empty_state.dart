import 'package:flutter/material.dart';

import '../core_theme.dart';

// Mensaje para pantallas sin datos: icono, título, explicación y un botón
// opcional (por ejemplo "Aún no tienes proyectos").
class EmptyState extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;
  final Widget? accion;

  const EmptyState({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.primarioClaro,
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 34, color: AppColors.primario),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(mensaje, textAlign: TextAlign.center),
            if (accion != null) ...[
              const SizedBox(height: AppSpacing.md),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}
