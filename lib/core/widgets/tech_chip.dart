import 'package:flutter/material.dart';

/// Etiqueta de tecnología con un color propio por tecnología.
class TechChip extends StatelessWidget {
  final String texto;
  final VoidCallback? onDeleted;
  final bool compacto;

  const TechChip({
    super.key,
    required this.texto,
    this.onDeleted,
    this.compacto = false,
  });

  // Colores fijos para las tecnologías más comunes.
  static const Map<String, Color> _conocidos = {
    'flutter': Color(0xFF0284C7),
    'dart': Color(0xFF0E7490),
    'firebase': Color(0xFFD97706),
    'provider': Color(0xFF7C3AED),
    'java': Color(0xFFDC2626),
    'mysql': Color(0xFF0369A1),
    'postgresql': Color(0xFF1D4ED8),
    'html': Color(0xFFEA580C),
    'css': Color(0xFF2563EB),
    'javascript': Color(0xFFA16207),
    'python': Color(0xFF1D4ED8),
    'pandas': Color(0xFF6D28D9),
    'react': Color(0xFF0891B2),
    'node.js': Color(0xFF15803D),
    'express': Color(0xFF374151),
    'git': Color(0xFFC2410C),
  };

  // Paleta para tecnologías que no están en la lista anterior.
  static const List<Color> _paleta = [
    Color(0xFF4F46E5),
    Color(0xFF0891B2),
    Color(0xFF7C3AED),
    Color(0xFF15803D),
    Color(0xFFDB2777),
    Color(0xFFB45309),
  ];

  // Elige el color: el conocido o uno de la paleta según el texto, así la misma
  // tecnología siempre sale del mismo color.
  static Color colorPara(String tecnologia) {
    final clave = tecnologia.trim().toLowerCase();
    final conocido = _conocidos[clave];
    if (conocido != null) return conocido;
    final suma = clave.codeUnits.fold(0, (a, b) => a + b);
    return _paleta[suma % _paleta.length];
  }

  @override
  Widget build(BuildContext context) {
    final color = colorPara(texto);
    return Container(
      padding: EdgeInsets.only(
        left: compacto ? 8 : 12,
        right: onDeleted != null ? 4 : (compacto ? 8 : 12),
        top: compacto ? 3 : 6,
        bottom: compacto ? 3 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            texto,
            style: TextStyle(
              fontSize: compacto ? 11 : 12.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (onDeleted != null)
            InkWell(
              onTap: onDeleted,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  Icons.close,
                  size: 15,
                  color: color,
                  semanticLabel: 'Quitar $texto',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
