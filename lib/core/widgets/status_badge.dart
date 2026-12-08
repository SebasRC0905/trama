import 'package:flutter/material.dart';

import '../../models/skill_analysis_model.dart';
import '../core_theme.dart';

// Color por estado: verde demostrada, naranja en desarrollo, rojo por desarrollar.
Color colorDeEstado(SkillStatus estado) => switch (estado) {
  SkillStatus.demostrada => AppColors.exito,
  SkillStatus.enDesarrollo => AppColors.advertencia,
  SkillStatus.porDesarrollar => AppColors.peligro,
};

// Icono por estado, para que el estado no dependa solo del color.
IconData iconoDeEstado(SkillStatus estado) => switch (estado) {
  SkillStatus.demostrada => Icons.check_circle_rounded,
  SkillStatus.enDesarrollo => Icons.timelapse_rounded,
  SkillStatus.porDesarrollar => Icons.radio_button_unchecked_rounded,
};

/// Indicador del estado de una habilidad: icono + texto con su color.
class StatusBadge extends StatelessWidget {
  final SkillStatus estado;

  /// En la comparación con el perfil se muestra "Completada".
  final bool comoRequisito;

  const StatusBadge({
    super.key,
    required this.estado,
    this.comoRequisito = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = colorDeEstado(estado);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(iconoDeEstado(estado), size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            comoRequisito ? estado.etiquetaRequisito : estado.etiqueta,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
