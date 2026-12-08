import 'package:flutter/material.dart';

import 'app_exception.dart';
import 'core_theme.dart';

/// Mensaje breve en la parte inferior (confirmaciones y errores).
void mostrarAviso(BuildContext context, String mensaje, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: error ? AppColors.peligro : AppColors.textoPrincipal,
        duration: Duration(seconds: error ? 4 : 2),
        content: Row(
          children: [
            Icon(
              error ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.md - 4),
            Expanded(child: Text(mensaje)),
          ],
        ),
      ),
    );
}

// Atajo para mostrar un error en rojo con su mensaje en español.
void mostrarError(BuildContext context, Object error) =>
    mostrarAviso(context, mensajeDeError(error), error: true);

/// Diálogo de confirmación; devuelve true si el usuario acepta.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String accion,
  bool destructiva = false,
}) async {
  // showDialog espera a que el usuario pulse Cancelar (false) o la acción (true).
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: destructiva
              ? TextButton.styleFrom(foregroundColor: AppColors.peligro)
              : null,
          child: Text(accion),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}
