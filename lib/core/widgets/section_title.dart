import 'package:flutter/material.dart';

import '../core_theme.dart';

// Título de sección con un enlace opcional a la derecha ("Ver todos").
class SectionTitle extends StatelessWidget {
  final String texto;
  final String? accion;
  final VoidCallback? onAccion;

  const SectionTitle({
    super.key,
    required this.texto,
    this.accion,
    this.onAccion,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textoPrincipal,
            ),
          ),
        ),
        if (accion != null)
          TextButton(
            onPressed: onAccion,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
            child: Text(accion!),
          ),
      ],
    );
  }
}
