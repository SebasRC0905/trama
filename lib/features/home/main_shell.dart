import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/trama_navigation_bar.dart';
import '../../providers/session_provider.dart';
import '../auth/session_navigation.dart';
import '../profile/user_profile_screen.dart';
import '../projects/project_list_screen.dart';
import '../skills/skills_screen.dart';
import 'home_screen.dart';

/// Contenedor con la barra de navegación inferior.
class MainShell extends StatefulWidget {
  final int indiceInicial;

  const MainShell({super.key, this.indiceInicial = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _indice = widget.indiceInicial;
  SessionProvider? _sesion;
  bool _saliendo = false;

  // Empieza a vigilar la sesión en cuanto la pantalla tiene acceso a los providers.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sesion = context.read<SessionProvider>();
    if (!identical(sesion, _sesion)) {
      _sesion?.removeListener(_revisarSesion);
      _sesion = sesion..addListener(_revisarSesion);
    }
  }

  // Si la sesión termina (el usuario la cerró o Firebase la invalidó, por
  // ejemplo al borrar la cuenta), se regresa a la pantalla de acceso.
  void _revisarSesion() {
    if (_saliendo || !mounted || _sesion!.autenticado) return;
    _saliendo = true;
    irAlAcceso(context);
  }

  @override
  void dispose() {
    _sesion?.removeListener(_revisarSesion);
    super.dispose();
  }

  // Cambia de pestaña al tocar la barra inferior.
  void _irA(int indice) => setState(() => _indice = indice);

  // Las 4 pestañas de la app: Inicio, Proyectos, Habilidades y Perfil.
  @override
  Widget build(BuildContext context) {
    final pestanas = [
      HomeScreen(onIrA: _irA),
      const ProjectListScreen(),
      const SkillsScreen(),
      UserProfileScreen(onIrA: _irA),
    ];
    return Scaffold(
      // IndexedStack conserva la búsqueda y el scroll de cada pestaña.
      // HeroMode evita que las pestañas ocultas repitan las animaciones Hero
      // de las tarjetas (el mismo proyecto aparece en Inicio y en Proyectos).
      body: IndexedStack(
        index: _indice,
        children: [
          for (var i = 0; i < pestanas.length; i++)
            HeroMode(enabled: i == _indice, child: pestanas[i]),
        ],
      ),
      bottomNavigationBar: TramaNavigationBar(indice: _indice, onChanged: _irA),
    );
  }
}
