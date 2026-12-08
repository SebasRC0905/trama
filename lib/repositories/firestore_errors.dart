import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

import '../core/app_exception.dart';

/// Tiempo máximo de espera de una lectura antes de avisar al usuario.
const tiempoLectura = Duration(seconds: 15);

/// Tiempo que se espera la confirmación del servidor en una escritura.
const tiempoEscritura = Duration(seconds: 6);

/// Convierte errores de Firestore en mensajes para el usuario.
// Revisa qué tipo de error ocurrió (sin internet, sin permiso, etc.)
// y devuelve un AppException con un texto que el usuario entienda.
AppException errorDeFirestore(Object error) {
  if (error is AppException) return error;
  if (error is TimeoutException) {
    return const AppException(
      'No hay conexión. Revisa tu red e inténtalo de nuevo.',
    );
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
      case 'unauthenticated':
        return const AppException(
          'No tienes permiso para esta acción. Vuelve a iniciar sesión.',
        );
      case 'unavailable':
      case 'deadline-exceeded':
        return const AppException(
          'El servicio no está disponible. Revisa tu conexión.',
        );
      case 'not-found':
        return const AppException('La información ya no existe.');
      case 'resource-exhausted':
        return const AppException(
          'Se alcanzó el límite de uso. Inténtalo más tarde.',
        );
    }
    return AppException('Error de la base de datos (${error.code}).');
  }
  return const AppException('Ocurrió un error inesperado. Inténtalo de nuevo.');
}

/// Lectura con tiempo límite y mensajes claros.
// Envoltura para todas las lecturas: les pone tiempo límite y convierte
// cualquier error en un mensaje claro.
Future<T> leerDeFirestore<T>(Future<T> Function() lectura) async {
  try {
    return await lectura().timeout(tiempoLectura);
  } catch (e) {
    throw errorDeFirestore(e);
  }
}

/// Escritura: Firestore la aplica al instante en el dispositivo (la lista se
/// actualiza sola) y la sube al servidor en cuanto hay conexión. Si el
/// servidor no confirma pronto, la escritura queda en cola y NO es un error:
/// no hay que repetirla ni deshacerla.
Future<void> escribirEnFirestore(Future<void> Function() escritura) async {
  try {
    await escritura().timeout(tiempoEscritura);
  } on TimeoutException {
    // Pendiente de sincronizar; Firestore la enviará sola.
  } catch (e) {
    throw errorDeFirestore(e);
  }
}
