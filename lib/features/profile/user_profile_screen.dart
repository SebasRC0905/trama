import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../models/skill_analysis_model.dart';
import '../../models/user_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../onboarding/profile_selection_screen.dart';
import '../onboarding/splash_screen.dart';

class _Logro {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final bool logrado;
  const _Logro(this.icono, this.titulo, this.descripcion, this.logrado);
}

class UserProfileScreen extends StatelessWidget {
  final ValueChanged<int> onIrA;

  const UserProfileScreen({super.key, required this.onIrA});

  List<_Logro> _logros(ProjectsProvider proyectos, SkillsReport reporte) {
    final conEvidencia = proyectos.proyectos
        .where((p) => p.evidencias.isNotEmpty)
        .length;
    final preparacion = reporte.comparacion?.porcentaje ?? 0;
    return [
      _Logro(
        Icons.flag_rounded,
        'Primer proyecto',
        'Registra tu primer proyecto.',
        proyectos.cantidad >= 1,
      ),
      _Logro(
        Icons.folder_special_rounded,
        'Portafolio en marcha',
        'Registra 8 proyectos.',
        proyectos.cantidad >= 8,
      ),
      _Logro(
        Icons.attach_file_rounded,
        'Con evidencias',
        'Ten 3 proyectos con al menos una evidencia.',
        conEvidencia >= 3,
      ),
      _Logro(
        Icons.verified_rounded,
        'Habilidades sólidas',
        'Demuestra 5 habilidades.',
        reporte.contar(SkillStatus.demostrada) >= 5,
      ),
      _Logro(
        Icons.rocket_launch_rounded,
        'Listo para postular',
        'Alcanza 90% de preparación en tu objetivo.',
        preparacion >= 0.9,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<ProfileProvider>();
    final proyectos = context.watch<ProjectsProvider>();
    final reporte = context.watch<SkillsReport>();
    final usuario = perfil.usuario;
    final logros = _logros(proyectos, reporte);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: [
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.primarioClaro,
                    backgroundImage: AssetImage(
                      usuario?.rutaAvatar ?? 'assets/images/avatar.png',
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primario,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.fondo, width: 3),
                      ),
                      child: const Icon(
                        Icons.photo_camera_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md - 4),
            Text(
              usuario?.nombre ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(usuario?.carrera ?? '', textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md - 4),
            Center(
              child: FilledButton.tonal(
                onPressed: usuario == null
                    ? null
                    : () => _editarPerfil(context, usuario),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primarioClaro,
                  foregroundColor: AppColors.primario,
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
                child: const Text('Editar perfil'),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _Grupo(
              children: [
                _Opcion(
                  icono: Icons.folder_outlined,
                  titulo: 'Mis proyectos',
                  valor: '${proyectos.cantidad}',
                  onTap: () => onIrA(1),
                ),
                _Opcion(
                  icono: Icons.diamond_outlined,
                  titulo: 'Mis habilidades',
                  valor: '${reporte.habilidades.length}',
                  onTap: () => onIrA(2),
                ),
                _Opcion(
                  icono: Icons.track_changes_rounded,
                  titulo: 'Mi objetivo profesional',
                  subtitulo: perfil.objetivo?.puesto ?? 'Sin elegir',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const ProfileSelectionScreen(desdeOnboarding: false),
                    ),
                  ),
                ),
                _Opcion(
                  icono: Icons.emoji_events_outlined,
                  titulo: 'Logros',
                  valor: '${logros.where((l) => l.logrado).length}',
                  onTap: () => _mostrarLogros(context, logros),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _Grupo(
              children: [
                _Opcion(
                  icono: Icons.settings_outlined,
                  titulo: 'Configuración',
                  onTap: () => _acercaDe(context),
                ),
                _Opcion(
                  icono: Icons.logout_rounded,
                  titulo: 'Cerrar sesión',
                  color: AppColors.peligro,
                  onTap: () => _cerrarSesion(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editarPerfil(BuildContext context, AppUser usuario) async {
    final nombre = TextEditingController(text: usuario.nombre);
    final carrera = TextEditingController(text: usuario.carrera);
    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar perfil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombre,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: AppSpacing.md - 4),
            TextField(
              controller: carrera,
              decoration: const InputDecoration(labelText: 'Carrera'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (guardar == true && nombre.text.trim().isNotEmpty && context.mounted) {
      await context.read<ProfileProvider>().actualizarUsuario(
        nombre: nombre.text.trim(),
        carrera: carrera.text.trim(),
      );
    }
    nombre.dispose();
    carrera.dispose();
  }

  void _mostrarLogros(BuildContext context, List<_Logro> logros) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Logros', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              for (final l in logros)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: l.logrado
                        ? AppColors.advertencia.withValues(alpha: 0.15)
                        : AppColors.primarioClaro,
                    child: Icon(
                      l.logrado ? l.icono : Icons.lock_outline_rounded,
                      color: l.logrado
                          ? AppColors.advertencia
                          : AppColors.textoSecundario,
                    ),
                  ),
                  title: Text(
                    l.titulo,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l.descripcion),
                  trailing: l.logrado
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.exito,
                        )
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _acercaDe(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Trama',
      applicationVersion: '1.0.0 · Etapa 1 (MVP)',
      applicationIcon: Image.asset('assets/images/trama_logo.png', width: 48),
      children: const [
        Text(
          'Trama relaciona tus proyectos académicos con las habilidades que '
          'demuestran. En esta etapa los datos son locales (JSON en assets) '
          'y los cambios se pierden al cerrar la app. En la Etapa 2 se '
          'conectará Firebase.',
        ),
      ],
    );
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Volverás a la pantalla de inicio y tendrás que elegir de nuevo tu '
          'objetivo profesional.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.peligro),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;
    await context.read<ProfileProvider>().reiniciar();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const SplashScreen()),
      (route) => false,
    );
  }
}

class _Grupo extends StatelessWidget {
  final List<Widget> children;
  const _Grupo({required this.children});

  @override
  Widget build(BuildContext context) {
    // Material (y no Container) para que se vea el efecto al tocar cada fila.
    return Material(
      color: AppColors.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.borde),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 56),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final String? valor;
  final Color? color;
  final VoidCallback onTap;

  const _Opcion({
    required this.icono,
    required this.titulo,
    required this.onTap,
    this.subtitulo,
    this.valor,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tono = color ?? AppColors.textoPrincipal;
    return ListTile(
      onTap: onTap,
      leading: Icon(icono, color: color ?? AppColors.primario),
      title: Text(
        titulo,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: tono,
          fontSize: 14.5,
        ),
      ),
      subtitle: subtitulo == null ? null : Text(subtitulo!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (valor != null)
            Text(
              valor!,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textoPrincipal,
              ),
            ),
          if (color == null)
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textoSecundario,
            ),
        ],
      ),
    );
  }
}
