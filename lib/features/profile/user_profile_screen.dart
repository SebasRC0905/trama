import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/feedback.dart';
import '../../core/image_picker_helper.dart';
import '../../core/widgets/user_avatar.dart';
import '../../models/skill_analysis_model.dart';
import '../../models/user_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../../providers/session_provider.dart';
import '../onboarding/profile_selection_screen.dart';
import '../portfolio/portfolio_screen.dart';

// Datos de un logro: icono, título, descripción y si ya se consiguió.
class _Logro {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final bool logrado;
  const _Logro(this.icono, this.titulo, this.descripcion, this.logrado);
}

// Pestaña Perfil: foto, datos, accesos a proyectos, habilidades, objetivo,
// portafolio, logros, información de la app y cierre de sesión.
class UserProfileScreen extends StatelessWidget {
  final ValueChanged<int> onIrA;

  const UserProfileScreen({super.key, required this.onIrA});

  // Calcula los 5 logros a partir de los proyectos y las habilidades.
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

  // Arma la pantalla con la foto, los datos y los grupos de opciones.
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
            // Foto de perfil con botón de cámara para cambiarla.
            Center(child: _FotoPerfil(usuario: usuario)),
            const SizedBox(height: AppSpacing.md - 4),
            Text(
              usuario?.nombre ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (usuario?.carrera.isNotEmpty ?? false)
              Text(usuario!.carrera, textAlign: TextAlign.center),
            Text(
              usuario?.correo ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5),
            ),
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
                // Opciones del perfil; cada una abre su pantalla o su diálogo.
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
                          const ProfileSelectionScreen(primeraVez: false),
                    ),
                  ),
                ),
                _Opcion(
                  icono: Icons.badge_outlined,
                  titulo: 'Compartir portafolio',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PortfolioScreen(),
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
                  icono: Icons.info_outline_rounded,
                  titulo: 'Acerca de Trama',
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

  // Abre el diálogo de Editar perfil y guarda nombre y carrera en Firestore.
  Future<void> _editarPerfil(BuildContext context, AppUser usuario) async {
    final datos = await showDialog<({String nombre, String carrera})>(
      context: context,
      builder: (context) => _DialogoEditarPerfil(usuario: usuario),
    );
    if (datos == null || !context.mounted) return;
    try {
      await context.read<ProfileProvider>().actualizarUsuario(
        nombre: datos.nombre,
        carrera: datos.carrera,
      );
      if (context.mounted) mostrarAviso(context, 'Perfil actualizado');
    } catch (e) {
      if (context.mounted) mostrarError(context, e);
    }
  }

  // Hoja inferior con la lista de logros conseguidos y pendientes.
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

  // Diálogo Acerca de Trama, con acceso a las licencias de los paquetes.
  void _acercaDe(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Trama',
      applicationVersion: '2.0.0 · Proyecto final',
      applicationIcon: Image.asset('assets/images/trama_logo.png', width: 48),
      children: const [
        Text(
          'Trama relaciona tus proyectos académicos con las habilidades que '
          'demuestran y las compara con un perfil profesional. Tus datos se '
          'guardan en Firebase y solo tú puedes verlos. La comparación es una '
          'guía de autoevaluación, no una certificación.',
        ),
      ],
    );
  }

  // Pide confirmación y cierra la sesión en Firebase.
  Future<void> _cerrarSesion(BuildContext context) async {
    final acepta = await confirmar(
      context,
      titulo: '¿Cerrar sesión?',
      mensaje: 'Tus proyectos seguirán guardados en tu cuenta.',
      accion: 'Cerrar sesión',
      destructiva: true,
    );
    if (!acepta || !context.mounted) return;
    try {
      // MainShell detecta que la sesión terminó y regresa al acceso.
      await context.read<SessionProvider>().cerrarSesion();
    } catch (e) {
      if (context.mounted) mostrarError(context, e);
    }
  }
}

// Diálogo con los campos nombre y carrera.
class _DialogoEditarPerfil extends StatefulWidget {
  final AppUser usuario;
  const _DialogoEditarPerfil({required this.usuario});

  @override
  State<_DialogoEditarPerfil> createState() => _DialogoEditarPerfilState();
}

class _DialogoEditarPerfilState extends State<_DialogoEditarPerfil> {
  final _formKey = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.usuario.nombre);
  late final _carrera = TextEditingController(text: widget.usuario.carrera);

  @override
  void dispose() {
    _nombre.dispose();
    _carrera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar perfil'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nombre,
              maxLength: 50,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                counterText: '',
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Escribe al menos 3 letras'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md - 4),
            TextFormField(
              controller: _carrera,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Carrera',
                hintText: 'Ej. Ingeniería en TI',
                counterText: '',
              ),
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
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, (
              nombre: _nombre.text.trim(),
              carrera: _carrera.text.trim(),
            ));
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

// Foto del usuario; muestra un indicador mientras sube una nueva.
class _FotoPerfil extends StatefulWidget {
  final AppUser? usuario;
  const _FotoPerfil({required this.usuario});

  @override
  State<_FotoPerfil> createState() => _FotoPerfilState();
}

class _FotoPerfilState extends State<_FotoPerfil> {
  bool _subiendo = false;

  // Elige la imagen y la sube con ProfileProvider.actualizarFoto.
  Future<void> _cambiarFoto() async {
    final perfil = context.read<ProfileProvider>();
    try {
      final bytes = await elegirImagen(context);
      if (bytes == null) return;
      setState(() => _subiendo = true);
      await perfil.actualizarFoto(bytes);
      if (mounted) mostrarAviso(context, 'Foto actualizada');
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _subiendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Cambiar foto de perfil',
      child: GestureDetector(
        onTap: _subiendo || widget.usuario == null ? null : _cambiarFoto,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(usuario: widget.usuario, radio: 48),
            if (_subiendo)
              const Positioned.fill(
                child: CircleAvatar(
                  backgroundColor: Colors.black38,
                  child: CircularProgressIndicator(color: Colors.white),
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
    );
  }
}

// Tarjeta blanca que agrupa varias opciones.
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

// Fila de opción con icono, texto, valor opcional y flecha.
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
