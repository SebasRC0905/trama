import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/feedback.dart';
import '../../providers/profile_provider.dart';
import '../../providers/session_provider.dart';
import '../home/main_shell.dart';
import '../onboarding/profile_selection_screen.dart';
import 'auth_screen.dart';

/// Después de iniciar sesión: espera los datos del usuario y abre el inicio,
/// o la selección de objetivo si todavía no elige uno.
Future<void> entrarALaApp(BuildContext context) async {
  // Se pasa la sesión al perfil en este momento (el ProxyProvider lo haría
  // hasta el siguiente frame). Si la carga anterior falló, se reintenta.
  final sesion = context.read<SessionProvider>().usuario;
  final perfil = context.read<ProfileProvider>();
  // Espera a que se carguen los datos del usuario desde Firestore.
  if (sesion == null) return;
  await perfil.prepararSesion(sesion);
  if (!context.mounted) return;
  // Si los datos no cargaron (por ejemplo, sin internet), avisa y no avanza.
  if (perfil.error != null) {
    mostrarAviso(context, perfil.error!, error: true);
    return;
  }
  // Abre la siguiente pantalla y borra el historial: sin objetivo va a elegirlo,
  // con objetivo va directo a la app (MainShell).
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) => perfil.objetivo == null
          ? const ProfileSelectionScreen()
          : const MainShell(),
    ),
    (route) => false,
  );
}

/// Al cerrar sesión se regresa a la pantalla de acceso.
void irAlAcceso(BuildContext context) {
  ScaffoldMessenger.of(context).clearSnackBars();
  // Regresa al inicio de sesión y borra el historial para no volver atrás.
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => const AuthScreen()),
    (route) => false,
  );
}
