import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../providers/profile_provider.dart';
import '../../providers/session_provider.dart';
import '../auth/session_navigation.dart';
import 'onboarding_screen.dart';

// Primera pantalla de la app: muestra el logo mientras carga los catálogos
// y revisa si ya había una sesión iniciada.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _listo = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Se espera al primer frame para poder usar los providers del contexto.
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargarDatos());
  }

  // Hace varias cosas al mismo tiempo con Future.wait: carga los catálogos,
  // espera el estado de la sesión, deja ver el logo un momento y precarga imágenes.
  Future<void> _cargarDatos() async {
    setState(() => _error = null);
    final sesion = context.read<SessionProvider>();
    final perfil = context.read<ProfileProvider>();
    await Future.wait([
      if (!perfil.catalogoCargado) perfil.cargarCatalogo(),
      // Firebase recuerda la sesión: se espera a saber si ya había una.
      sesion.esperarEstadoInicial(),
      Future.delayed(const Duration(milliseconds: 1200)),
      // Las ilustraciones del onboarding se cargan aquí para que no
      // aparezcan de golpe al cambiar de pantalla.
      for (var i = 1; i <= 3; i++)
        precacheImage(AssetImage('assets/images/onboarding_$i.png'), context),
    ]);
    if (!mounted) return;
    // Si los catálogos no cargaron, muestra el error con un botón para reintentar.
    if (perfil.errorCatalogo != null) {
      setState(() => _error = perfil.errorCatalogo);
      return;
    }
    final usuario = sesion.usuario;
    // Sin sesión: se muestra el botón Comenzar que lleva al onboarding.
    if (usuario == null) {
      setState(() => _listo = true);
      return;
    }
    // Con sesión guardada se entra directo, sin pasar por el onboarding.
    await entrarALaApp(context);
    if (mounted && perfil.error != null) setState(() => _error = perfil.error);
  }

  // Botón Comenzar: reemplaza el splash por el onboarding (no se puede volver).
  void _comenzar() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingScreen()),
    );
  }

  // Fondo oscuro con el logo, el lema y, según el estado, los puntos de carga,
  // el botón Comenzar o el mensaje de error.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.oscuro, AppColors.oscuroProfundo],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(top: -60, right: -70, child: _Mancha(size: 220)),
            const Positioned(bottom: 120, left: -90, child: _Mancha(size: 200)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.7, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutBack,
                      builder: (context, escala, child) =>
                          Transform.scale(scale: escala, child: child),
                      child: Image.asset(
                        'assets/images/trama_logo.png',
                        width: 112,
                        height: 112,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      'Trama',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Demuestra lo que sabes hacer',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Tus proyectos también cuentan.\nTransfórmalos en habilidades y oportunidades.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                    const Spacer(flex: 2),
                    SizedBox(
                      height: 56,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _error != null
                            ? _ErrorCarga(
                                mensaje: _error!,
                                onReintentar: _cargarDatos,
                              )
                            : _listo
                            ? SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _comenzar,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFC7CBFF),
                                    foregroundColor: AppColors.oscuro,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text('Comenzar'),
                                ),
                              )
                            : const Center(child: _PuntosCarga()),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Círculo difuminado decorativo del fondo.
class _Mancha extends StatelessWidget {
  final double size;
  const _Mancha({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.primario.withValues(alpha: 0.55),
            AppColors.primario.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

// Tres puntos animados que indican que la app está cargando.
class _PuntosCarga extends StatefulWidget {
  const _PuntosCarga();

  @override
  State<_PuntosCarga> createState() => _PuntosCargaState();
}

class _PuntosCargaState extends State<_PuntosCarga>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Cargando',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final fase = (_controller.value * 3 - i) % 3;
            final activo = fase >= 0 && fase < 1;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: activo ? 0.95 : 0.35),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// Mensaje de error del splash con botón para reintentar.
class _ErrorCarga extends StatelessWidget {
  final String mensaje;
  final VoidCallback onReintentar;
  const _ErrorCarga({required this.mensaje, required this.onReintentar});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            mensaje,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
        TextButton(onPressed: onReintentar, child: const Text('Reintentar')),
      ],
    );
  }
}
