import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/core_theme.dart';
import 'features/onboarding/splash_screen.dart';
import 'models/skill_analysis_model.dart';
import 'providers/profile_provider.dart';
import 'providers/projects_provider.dart';
import 'repositories/local_profile_repository.dart';
import 'repositories/local_project_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/project_repository.dart';
import 'services/skill_analyzer.dart';

void main() {
  // Etapa 1: los datos salen de assets/data. En la Etapa 2 basta con cambiar
  // estas dos líneas por las implementaciones con Firebase.
  final ProjectRepository proyectos = LocalProjectRepository();
  final ProfileRepository perfil = LocalProfileRepository();

  runApp(TramaApp(proyectos: proyectos, perfil: perfil));
}

class TramaApp extends StatelessWidget {
  final ProjectRepository proyectos;
  final ProfileRepository perfil;
  final Widget home;

  const TramaApp({
    super.key,
    required this.proyectos,
    required this.perfil,
    this.home = const SplashScreen(),
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProjectsProvider(proyectos)),
        ChangeNotifierProvider(create: (_) => ProfileProvider(perfil)),
        // Se recalcula cada vez que cambian los proyectos o el objetivo.
        ProxyProvider2<ProjectsProvider, ProfileProvider, SkillsReport>(
          update: (_, proyectos, perfil, _) =>
              const SkillAnalyzer().generarReporte(
                catalogo: perfil.habilidades,
                proyectos: proyectos.proyectos,
                guias: perfil.guias,
                objetivo: perfil.objetivo,
              ),
        ),
      ],
      child: MaterialApp(
        title: 'Trama',
        debugShowCheckedModeBanner: false,
        theme: buildTramaTheme(),
        // Textos de Material (tooltips, diálogos, menús) en español.
        locale: const Locale('es', 'MX'),
        supportedLocales: const [Locale('es', 'MX'), Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
      ),
    );
  }
}
