import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/feedback.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/segmented_tabs.dart';
import '../../providers/profile_provider.dart';
import '../../providers/session_provider.dart';
import 'session_navigation.dart';

final _formatoCorreo = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

String? validarCorreo(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Escribe tu correo';
  if (!_formatoCorreo.hasMatch(texto)) return 'El correo no es válido';
  return null;
}

/// Inicio de sesión y registro con correo y contraseña.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  final _confirmacion = TextEditingController();
  bool _esRegistro = false;
  bool _ocultarContrasena = true;
  // Ocupado durante todo el envío: autenticación y carga de datos.
  bool _enviando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    _confirmacion.dispose();
    super.dispose();
  }

  void _cambiarModo(int indice) {
    setState(() => _esRegistro = indice == 1);
    _formKey.currentState?.reset();
  }

  Future<void> _enviar() async {
    FocusScope.of(context).unfocus();
    if (_enviando || !_formKey.currentState!.validate()) return;
    setState(() => _enviando = true);
    final sesion = context.read<SessionProvider>();
    final perfil = context.read<ProfileProvider>();
    final correo = _correo.text.trim();
    try {
      if (_esRegistro) {
        final nombre = _nombre.text.trim();
        await sesion.registrar(
          nombre: nombre,
          correo: correo,
          contrasena: _contrasena.text,
        );
        await perfil.completarRegistro(sesion.usuario!, nombre: nombre);
      } else {
        await sesion.iniciarSesion(
          correo: correo,
          contrasena: _contrasena.text,
        );
      }
      if (!mounted) return;
      await entrarALaApp(context);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _recuperarContrasena() async {
    final correo = await showDialog<String>(
      context: context,
      builder: (context) => _DialogoRecuperacion(correoInicial: _correo.text),
    );
    if (correo == null || !mounted) return;
    try {
      await context.read<SessionProvider>().restablecerContrasena(correo);
      if (mounted) {
        mostrarAviso(
          context,
          'Te enviamos un correo a $correo para cambiar tu contraseña.',
        );
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final procesando = context.watch<SessionProvider>().procesando || _enviando;
    return Scaffold(
      backgroundColor: AppColors.superficie,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              // En tabletas o web el formulario no se estira de más.
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/trama_logo.png',
                        width: 72,
                        height: 72,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _esRegistro ? 'Crea tu cuenta' : 'Qué gusto verte',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _esRegistro
                          ? 'Guarda tus proyectos y consulta tu avance desde cualquier dispositivo.'
                          : 'Inicia sesión para ver tus proyectos y habilidades.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SegmentedTabs(
                      indice: _esRegistro ? 1 : 0,
                      opciones: const ['Iniciar sesión', 'Registrarse'],
                      onChanged: procesando ? (_) {} : _cambiarModo,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (_esRegistro) ...[
                      TextFormField(
                        controller: _nombre,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Escribe tu nombre (mínimo 3 letras)'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md - 4),
                    ],
                    TextFormField(
                      controller: _correo,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: validarCorreo,
                    ),
                    const SizedBox(height: AppSpacing.md - 4),
                    TextFormField(
                      controller: _contrasena,
                      obscureText: _ocultarContrasena,
                      textInputAction: _esRegistro
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onFieldSubmitted: _esRegistro ? null : (_) => _enviar(),
                      autofillHints: [
                        _esRegistro
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        helperText: _esRegistro
                            ? 'Usa al menos 6 caracteres.'
                            : null,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _ocultarContrasena
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          icon: Icon(
                            _ocultarContrasena
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(
                            () => _ocultarContrasena = !_ocultarContrasena,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Escribe tu contraseña';
                        }
                        if (_esRegistro && v.length < 6) {
                          return 'La contraseña debe tener al menos 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    if (_esRegistro) ...[
                      const SizedBox(height: AppSpacing.md - 4),
                      TextFormField(
                        controller: _confirmacion,
                        obscureText: _ocultarContrasena,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _enviar(),
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          prefixIcon: Icon(Icons.lock_reset_rounded),
                        ),
                        validator: (v) => v != _contrasena.text
                            ? 'Las contraseñas no coinciden'
                            : null,
                      ),
                    ],
                    if (!_esRegistro)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: procesando ? null : _recuperarContrasena,
                          child: const Text('¿Olvidaste tu contraseña?'),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      texto: _esRegistro ? 'Crear cuenta' : 'Entrar',
                      cargando: procesando,
                      onPressed: _enviar,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogoRecuperacion extends StatefulWidget {
  final String correoInicial;
  const _DialogoRecuperacion({required this.correoInicial});

  @override
  State<_DialogoRecuperacion> createState() => _DialogoRecuperacionState();
}

class _DialogoRecuperacionState extends State<_DialogoRecuperacion> {
  final _formKey = GlobalKey<FormState>();
  late final _correo = TextEditingController(text: widget.correoInicial.trim());

  @override
  void dispose() {
    _correo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Recuperar contraseña'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Te enviaremos un enlace para crear una nueva contraseña.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
              ),
              validator: validarCorreo,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, _correo.text.trim());
            }
          },
          child: const Text('Enviar'),
        ),
      ],
    );
  }
}
