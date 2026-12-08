import 'package:flutter/material.dart';

/// Botón principal de ancho completo ("Continuar", "Guardar proyecto"...).
class PrimaryButton extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final IconData? icono;
  final bool cargando;

  const PrimaryButton({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
    this.cargando = false,
  });

  // Si cargando es true muestra un indicador giratorio y desactiva el botón
  // para evitar que el usuario lo pulse dos veces.
  @override
  Widget build(BuildContext context) {
    final contenido = cargando
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[
                Icon(icono, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(texto, overflow: TextOverflow.ellipsis)),
            ],
          );
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: cargando ? null : onPressed,
        child: contenido,
      ),
    );
  }
}
