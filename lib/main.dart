import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/core_theme.dart';
import 'features/onboarding/splash_screen.dart';
import 'firebase_options.dart';
import 'models/skill_analysis_model.dart';
import 'providers/profile_provider.dart';
import 'providers/projects_provider.dart';
import 'providers/session_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/firebase_auth_repository.dart';
import 'repositories/firestore_media_repository.dart';
import 'repositories/firestore_profile_repository.dart';
import 'repositories/firestore_project_repository.dart';
import 'repositories/local_catalog_repository.dart';
import 'repositories/media_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/project_repository.dart';
import 'services/media_service.dart';
import 'services/skill_analyzer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    TramaApp(
      auth: FirebaseAuthRepository(),
      proyectos: FirestoreProjectRepository(),
      perfil: FirestoreProfileRepository(),
      media: FirestoreMediaRepository(),
      catalogo: LocalCatalogRepository(),
    ),
  );
}

class TramaApp extends StatelessWidget {
  final AuthRepository auth;
  final ProjectRepository proyectos;
  final ProfileRepository perfil;
  final MediaRepository media;
  final CatalogRepository catalogo;
  final Widget home;

  const TramaApp({
    super.key,
    required this.auth,
    required this.proyectos,
    required this.perfil,
    required this.media,
    required this.catalogo,
    this.home = const SplashScreen(),
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(
          create: (_) =>
              MediaService(media, uidActual: () => auth.usuarioActual?.uid),
        ),
        ChangeNotifierProvider(create: (_) => SessionProvider(auth)),
        // Proyectos y perfil siguen a la sesión: al iniciar sesión cargan los
        // datos del usuario y al cerrarla se vacían.
        ChangeNotifierProxyProvider<SessionProvider, ProjectsProvider>(
          create: (context) =>
              ProjectsProvider(proyectos, context.read<MediaService>()),
          update: (_, sesion, provider) =>
              provider!..actualizarSesion(sesion.usuario?.uid),
        ),
        ChangeNotifierProxyProvider<SessionProvider, ProfileProvider>(
          create: (context) =>
              ProfileProvider(catalogo, perfil, context.read<MediaService>()),
          update: (_, sesion, provider) =>
              provider!..actualizarSesion(sesion.usuario),
        ),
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
        // Textos de Material (tooltips, diálogos, calendario) en español.
        locale: const Locale('es', 'MX'),
        supportedLocales: const [Locale('es', 'MX'), Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: home,
      ),
    );
  }
}
