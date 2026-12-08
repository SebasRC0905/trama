import 'package:flutter/material.dart';

import '../core_theme.dart';

/// Selector de dos o más opciones ("Resumen | Habilidades",
/// "Iniciar sesión | Registrarse").
class SegmentedTabs extends StatelessWidget {
  final int indice;
  final List<String> opciones;
  final ValueChanged<int> onChanged;

  const SegmentedTabs({
    super.key,
    required this.indice,
    required this.opciones,
    required this.onChanged,
  });

  // Dibuja una opción por pestaña; la seleccionada se pinta de índigo.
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
