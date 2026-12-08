import 'package:flutter/material.dart';

import '../core_theme.dart';

/// Icono en recuadro redondeado para un perfil profesional.
class ProfileIcon extends StatelessWidget {
  final String icono;
  final bool seleccionado;
  final double size;

  const ProfileIcon({
    super.key,
    required this.icono,
    this.seleccionado = false,
    this.size = 44,
  });

  // Convierte el nombre del icono del JSON en un icono de Material.
  static IconData iconoPara(String clave) => switch (clave) {
    'frontend' => Icons.web_rounded,
    'backend' => Icons.dns_rounded,
    'movil' => Icons.phone_iphone_rounded,
    'datos' => Icons.insights_rounded,
    'seguridad' => Icons.shield_rounded,
    _ => Icons.work_outline_rounded,
  };

  // AnimatedContainer anima el cambio de color al seleccionar el perfil.
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: seleccionado ? AppColors.primario : AppColors.primarioClaro,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        iconoPara(icono),
        size: size * 0.5,
        color: seleccionado ? Colors.white : AppColors.primario,
      ),
    );
  }
}
