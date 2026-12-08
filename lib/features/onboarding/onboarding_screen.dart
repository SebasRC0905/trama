import 'package:flutter/material.dart';

import '../../core/core_theme.dart';
import '../auth/auth_screen.dart';

// Datos de cada página del onboarding: ilustración, título y texto.
class _Pagina {
  final String imagen;
  final String titulo;
  final String texto;
  const _Pagina(this.imagen, this.titulo, this.texto);
}

const _paginas = [
  _Pagina(
    'assets/images/onboarding_1.png',
    'Tus proyectos tienen más valor del que crees.',
    'Registra tus proyectos académicos y conviértelos en habilidades profesionales.',
  ),
  _Pagina(
    'assets/images/onboarding_2.png',
    'Descubre lo que ya sabes hacer.',
    'Trama agrupa las habilidades que respaldan tus proyectos y te muestra su nivel.',
  ),
  _Pagina(
    'assets/images/onboarding_3.png',
    'Compárate y sigue creciendo.',
    'Elige un perfil profesional, mira tu nivel de preparación y recibe sugerencias para mejorar.',
  ),
];

// Presentación de 3 páginas que explica la app antes de crear la cuenta.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _pagina = 0;

  bool get _esUltima => _pagina == _paginas.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Botón Saltar o fin del onboarding: abre la pantalla de inicio de sesión.
  void _irAlAcceso() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  // Botón de flecha: pasa a la siguiente página o, en la última, va al acceso.
  void _siguiente() {
    if (_esUltima) {
      _irAlAcceso();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  // PageView permite deslizar entre páginas; abajo están los puntos y la flecha.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.superficie,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Text(
                    '${_pagina + 1} / ${_paginas.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textoSecundario,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _irAlAcceso,
                    child: const Text('Saltar'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _paginas.length,
                onPageChanged: (i) => setState(() => _pagina = i),
                itemBuilder: (context, i) => _ContenidoPagina(_paginas[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Row(
                children: [
                  for (var i = 0; i < _paginas.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _pagina ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _pagina
                            ? AppColors.primario
                            : AppColors.primarioSuave,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _siguiente,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: Icon(
                        _esUltima
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        semanticLabel: _esUltima ? 'Empezar' : 'Siguiente',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Contenido de una página: imagen arriba y textos abajo.
class _ContenidoPagina extends StatelessWidget {
  final _Pagina pagina;
  const _ContenidoPagina(this.pagina);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset(
                  pagina.imagen,
                  height: (constraints.maxHeight * 0.55).clamp(180.0, 320.0),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                pagina.titulo,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.md - 4),
              Text(
                pagina.texto,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
