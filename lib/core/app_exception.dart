/// Error con un mensaje listo para mostrarse al usuario.
///
/// Los repositorios convierten los errores de Firebase en [AppException] para
/// que las pantallas no dependan de Firebase.
class AppException implements Exception {
  final String mensaje;

  const AppException(this.mensaje);

  @override
  String toString() => mensaje;
}

// Saca el texto de cualquier error: si es un AppException usa su mensaje,
// si no, muestra un mensaje genérico.
String mensajeDeError(Object error) => error is AppException
    ? error.mensaje
    : 'Ocurrió un error inesperado. Inténtalo de nuevo.';
