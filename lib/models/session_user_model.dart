/// Usuario con sesión iniciada (lo que entrega el servicio de autenticación).
class SessionUser {
  final String uid;
  final String correo;
  final String? nombre;

  const SessionUser({required this.uid, required this.correo, this.nombre});
}
