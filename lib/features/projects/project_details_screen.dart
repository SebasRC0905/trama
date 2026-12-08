import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_exception.dart';
import '../../core/core_theme.dart';
import '../../core/feedback.dart';
import '../../core/image_picker_helper.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/stored_image.dart';
import '../../core/widgets/tech_chip.dart';
import '../../models/project_model.dart';
import '../../models/skill_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../../services/skill_analyzer.dart';
import 'project_form_screen.dart';

// Opciones del menú de 3 puntos del detalle.
enum _Accion { editar, eliminar }

// Pantalla de detalle (CONSULTAR): portada, datos, tecnologías, habilidades
// y evidencias de un proyecto. Desde aquí se edita, elimina y destaca.
class ProjectDetailsScreen extends StatelessWidget {
  final Project proyecto;

  const ProjectDetailsScreen({super.key, required this.proyecto});

  // Ejecuta una acción y, si falla, muestra el error sin cerrar la pantalla.
  Future<void> _ejecutar(
    BuildContext context,
    Future<void> Function() accion,
  ) async {
    try {
      await accion();
    } catch (e) {
      if (context.mounted) mostrarError(context, e);
    }
  }

  // ELIMINAR con confirmación. Si el usuario acepta, se cierra el detalle y
  // se borra el proyecto; el aviso de resultado aparece en la lista.
  Future<void> _eliminar(BuildContext context, Project actual) async {
    final acepta = await confirmar(
      context,
      titulo: '¿Eliminar proyecto?',
      mensaje:
          '"${actual.nombre}" y sus evidencias se borrarán de forma '
          'permanente.',
      accion: 'Eliminar',
      destructiva: true,
    );
    if (!acepta || !context.mounted) return;
    final provider = context.read<ProjectsProvider>();
    // Se regresa a la lista primero; el aviso aparece ahí.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    try {
      await provider.eliminar(actual);
      messenger.showSnackBar(
        SnackBar(content: Text('"${actual.nombre}" se eliminó')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.peligro,
          content: Text(mensajeDeError(e)),
        ),
      );
    }
  }

  Future<void> _quitarEvidencia(
    BuildContext context,
    ProjectsProvider provider,
    Project proyecto,
    Evidence evidencia,
  ) async {
    final acepta = await confirmar(
      context,
      titulo: '¿Quitar evidencia?',
      mensaje: '"${evidencia.titulo}" se quitará del proyecto.',
      accion: 'Quitar',
      destructiva: true,
    );
    if (!acepta || !context.mounted) return;

    await _ejecutar(
      context,
      () => provider.eliminarEvidencia(proyecto, evidencia),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Se recibe el proyecto como argumento, pero se lee la versión más
    // reciente del provider para reflejar ediciones y evidencias nuevas.
    final provider = context.watch<ProjectsProvider>();
    final actual = provider.buscarPorId(proyecto.id);
    // Si el proyecto ya no existe (se borró en otro dispositivo), se avisa.
    if (actual == null && provider.cargado) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icono: Icons.folder_off_outlined,
          titulo: 'Este proyecto ya no existe',
          mensaje: 'Pudo haberse eliminado desde otro dispositivo.',
        ),
      );
    }
    final p = actual ?? proyecto;
    final perfil = context.watch<ProfileProvider>();
    const analizador = SkillAnalyzer();
    // La sección de habilidades muestra las competencias que respalda el
    // proyecto. El contador también incluye tecnologías requeridas por el perfil.
    final competencias = analizador
        .habilidadesDe(p, perfil.habilidades)
        .where((h) => h.categoria == SkillCategory.competencia)
        .toList();
    final objetivo = perfil.objetivo;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Encabezado que se encoge al hacer scroll, con la portada de fondo.
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            backgroundColor: AppColors.fondo,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: _BotonCircular(
                icono: Icons.arrow_back_rounded,
                tooltip: 'Regresar',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            actions: [
              _BotonCircular(
                icono: p.destacado
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: p.destacado ? AppColors.advertencia : null,
                tooltip: p.destacado
                    ? 'Quitar de destacados'
                    : 'Destacar en mi portafolio',
                onPressed: () =>
                    // Botón de estrella: marca o desmarca el proyecto como destacado.
                    _ejecutar(context, () => provider.alternarDestacado(p)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: Colors.black26,
                  // Menú de 3 puntos con Editar (abre el formulario) y Eliminar.
                  child: PopupMenuButton<_Accion>(
                    tooltip: 'Más opciones',
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: AppColors.textoPrincipal,
                    ),
                    onSelected: (accion) {
                      if (accion == _Accion.editar) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProjectFormScreen(proyecto: p),
                          ),
                        );
                      } else {
                        _eliminar(context, p);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: _Accion.editar,
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Editar'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: _Accion.eliminar,
                        child: ListTile(
                          leading: Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.peligro,
                          ),
                          title: Text(
                            'Eliminar',
                            style: TextStyle(color: AppColors.peligro),
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              // Hero anima la portada desde la tarjeta de la lista hasta el detalle.
              background: Hero(
                tag: 'proyecto-${p.id}',
                child: StoredImage(
                  imagenId: p.imagenId,
                  respaldo: p.rutaImagen,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            sliver: SliverList.list(
              children: [
                Text(
                  p.nombre,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md - 4,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 15,
                          color: AppColors.textoSecundario,
                        ),
                        const SizedBox(width: 6),
                        Text(p.fechaTexto),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarioClaro,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        p.tipo.etiqueta,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primario,
                        ),
                      ),
                    ),
                  ],
                ),
                if (objetivo != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  // Recuadro que dice cuántos requisitos del objetivo respalda este proyecto.
                  _Impacto(
                    cubiertos: analizador.requisitosQueRespalda(
                      p,
                      objetivo,
                      perfil.habilidades,
                    ),
                    total: objetivo.requisitos.length,
                    puesto: objetivo.puesto,
                  ),
                ],
                // Secciones de texto: descripción y aportación personal.
                const _Titulo('Descripción'),
                Text(p.descripcion, style: const TextStyle(height: 1.6)),
                if (p.aportacion.isNotEmpty) ...[
                  const _Titulo('Mi aportación'),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md - 2),
                    decoration: BoxDecoration(
                      color: AppColors.primarioClaro,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.person_pin_rounded,
                          size: 20,
                          color: AppColors.primario,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            p.aportacion,
                            style: const TextStyle(
                              height: 1.5,
                              color: AppColors.textoPrincipal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Chips con las tecnologías usadas.
                const _Titulo('Tecnologías'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [for (final t in p.tecnologias) TechChip(texto: t)],
                ),
                // Lista de habilidades que respalda el proyecto.
                const _Titulo('Habilidades que demuestra'),
                if (competencias.isEmpty)
                  const Text(
                    'Este proyecto aún no tiene habilidades asociadas.',
                  )
                else
                  for (final h in competencias)
                    _FilaHabilidad(nombre: h.nombre),
                _Titulo(
                  'Evidencias (${p.evidencias.length})',
                  accion: TextButton.icon(
                    // Botón Agregar: abre la hoja inferior con el formulario de evidencia.
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      enableDrag: false,
                      builder: (context) => _FormularioEvidencia(proyecto: p),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Agregar'),
                  ),
                ),
                if (p.evidencias.isEmpty)
                  const _SinEvidencias()
                else
                  for (final e in p.evidencias)
                    // Cada evidencia en una fila; la X la quita después de confirmar.
                    _FilaEvidencia(
                      evidencia: e,
                      onEliminar: () =>
                          _quitarEvidencia(context, provider, p, e),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Botón redondo blanco que se ve bien encima de la portada.
class _BotonCircular extends StatelessWidget {
  final IconData icono;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  const _BotonCircular({
    required this.icono,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 2,
        shadowColor: Colors.black26,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icono,
              size: 20,
              color: color ?? AppColors.textoPrincipal,
            ),
          ),
        ),
      ),
    );
  }
}

// Título de sección con un botón opcional a la derecha.
class _Titulo extends StatelessWidget {
  final String texto;
  final Widget? accion;
  const _Titulo(this.texto, {this.accion});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: accion == null ? AppSpacing.sm + 2 : 0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?accion,
        ],
      ),
    );
  }
}

// Recuadro verde con el número de requisitos cubiertos.
class _Impacto extends StatelessWidget {
  final int cubiertos;
  final int total;
  final String puesto;

  const _Impacto({
    required this.cubiertos,
    required this.total,
    required this.puesto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md - 4),
      decoration: BoxDecoration(
        color: AppColors.exito.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.exito.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.track_changes_rounded, color: AppColors.exito),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              'Respalda $cubiertos de $total requisitos de tu objetivo: $puesto',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Fila con palomita verde y el nombre de la habilidad.
class _FilaHabilidad extends StatelessWidget {
  final String nombre;
  const _FilaHabilidad({required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md - 4,
        vertical: AppSpacing.md - 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borde),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 20,
            color: AppColors.exito,
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              nombre,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Icono según el tipo de evidencia.
IconData _iconoEvidencia(String tipo) => switch (tipo) {
  'repositorio' => Icons.code_rounded,
  'enlace' => Icons.link_rounded,
  'captura' => Icons.image_outlined,
  'documento' => Icons.description_outlined,
  _ => Icons.attach_file_rounded,
};

// Fila de una evidencia: si es imagen la abre en el visor; si es enlace
// lo abre en el navegador con url_launcher.
class _FilaEvidencia extends StatelessWidget {
  final Evidence evidencia;
  final VoidCallback onEliminar;

  const _FilaEvidencia({required this.evidencia, required this.onEliminar});

  Future<void> _abrir(BuildContext context) async {
    if (evidencia.tieneImagen) {
      await showDialog<void>(
        context: context,
        builder: (context) => _VisorImagen(evidencia: evidencia),
      );
      return;
    }
    if (evidencia.esEnlace) {
      final uri = Uri.tryParse(evidencia.valor);
      final abierto =
          uri != null &&
          await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!abierto && context.mounted) {
        mostrarAviso(context, 'No se pudo abrir el enlace.', error: true);
      }
      return;
    }
    await Clipboard.setData(ClipboardData(text: evidencia.valor));
    if (context.mounted) mostrarAviso(context, 'Nombre del archivo copiado');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => _abrir(context),
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md - 4,
              AppSpacing.md - 4,
              AppSpacing.xs,
              AppSpacing.md - 4,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.borde),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                  child: evidencia.tieneImagen
                      ? StoredImage(
                          imagenId: evidencia.archivoId,
                          respaldo: 'assets/images/projects/cover_default.png',
                          width: 40,
                          height: 40,
                        )
                      : Container(
                          width: 40,
                          height: 40,
                          color: AppColors.primarioClaro,
                          child: Icon(
                            _iconoEvidencia(evidencia.tipo),
                            size: 20,
                            color: AppColors.primario,
                          ),
                        ),
                ),
                const SizedBox(width: AppSpacing.md - 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        evidencia.titulo,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textoPrincipal,
                        ),
                      ),
                      Text(
                        evidencia.tieneImagen
                            ? 'Toca para ver la imagen'
                            : evidencia.esEnlace
                            ? evidencia.valor
                            : '${evidencia.valor} · toca para copiar',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (evidencia.esEnlace)
                  const Icon(
                    Icons.open_in_new_rounded,
                    size: 18,
                    color: AppColors.textoSecundario,
                  ),
                IconButton(
                  tooltip: 'Quitar evidencia',
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: AppColors.textoSecundario,
                  onPressed: onEliminar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Visor a pantalla completa; InteractiveViewer permite hacer zoom.
class _VisorImagen extends StatelessWidget {
  final Evidence evidencia;
  const _VisorImagen({required this.evidencia});

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              maxScale: 4,
              child: StoredImage(
                imagenId: evidencia.archivoId,
                respaldo: 'assets/images/projects/cover_default.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Cerrar',
                  color: Colors.white,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text(
                    evidencia.titulo,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Mensaje cuando el proyecto todavía no tiene evidencias.
class _SinEvidencias extends StatelessWidget {
  const _SinEvidencias();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.advertencia.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.advertencia.withValues(alpha: 0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.advertencia),
          SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              'Este proyecto aún no tiene evidencias. Agrega un enlace, '
              'captura o documento que lo respalde.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// Hoja inferior para agregar una evidencia.
class _FormularioEvidencia extends StatefulWidget {
  final Project proyecto;
  const _FormularioEvidencia({required this.proyecto});

  @override
  State<_FormularioEvidencia> createState() => _FormularioEvidenciaState();
}

class _FormularioEvidenciaState extends State<_FormularioEvidencia> {
  // Los 4 tipos de evidencia con su texto para la lista desplegable.
  static const _tipos = {
    'repositorio': 'Repositorio',
    'enlace': 'Enlace',
    'captura': 'Captura de pantalla',
    'documento': 'Documento',
  };

  final _formKey = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _valor = TextEditingController();
  String _tipo = 'repositorio';
  Uint8List? _imagen;
  bool _guardando = false;
  bool _faltaImagen = false;
  // El error se muestra dentro de la hoja: un SnackBar quedaría detrás.
  String? _error;

  // La captura pide una imagen; repositorio y enlace piden una URL.
  bool get _esCaptura => _tipo == 'captura';
  bool get _necesitaEnlace => _tipo == 'repositorio' || _tipo == 'enlace';

  @override
  void dispose() {
    _titulo.dispose();
    _valor.dispose();
    super.dispose();
  }

  // Elige la imagen de la captura con la cámara o la galería.
  Future<void> _elegirImagen() async {
    try {
      final bytes = await elegirImagen(context);
      if (bytes != null) {
        setState(() {
          _imagen = bytes;
          _faltaImagen = false;
        });
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  // Valida el formulario (y que haya imagen si es captura) y guarda la evidencia.
  Future<void> _guardar() async {
    final valido = _formKey.currentState!.validate();
    setState(() => _faltaImagen = _esCaptura && _imagen == null);
    if (!valido || _faltaImagen) return;

    setState(() {
      _guardando = true;
      _error = null;
    });
    final evidencia = Evidence(
      tipo: _tipo,
      titulo: _titulo.text.trim(),
      valor: _esCaptura ? 'Imagen' : _valor.text.trim(),
    );
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<ProjectsProvider>().agregarEvidencia(
        widget.proyecto,
        evidencia,
        imagen: _esCaptura ? _imagen : null,
      );
      if (!mounted) return;
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Evidencia agregada')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = mensajeDeError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Mientras se guarda no se puede cerrar la hoja.
    return PopScope(
      canPop: !_guardando,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Agregar evidencia',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                // Lista desplegable para elegir el tipo de evidencia.
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _tipo,
                  decoration: const InputDecoration(labelText: 'Tipo'),
                  items: [
                    for (final e in _tipos.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: _guardando
                      ? null
                      : (v) => setState(() => _tipo = v ?? _tipo),
                ),
                const SizedBox(height: AppSpacing.md - 4),
                TextFormField(
                  controller: _titulo,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: 'Título',
                    hintText: _esCaptura
                        ? 'Ej. Pantalla de inicio'
                        : 'Ej. Repositorio en GitHub',
                    counterText: '',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Escribe un título'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md - 4),
                if (_esCaptura)
                  _SelectorCaptura(
                    imagen: _imagen,
                    error: _faltaImagen,
                    onElegir: _guardando ? null : _elegirImagen,
                  )
                else
                  TextFormField(
                    controller: _valor,
                    keyboardType: _necesitaEnlace
                        ? TextInputType.url
                        : TextInputType.text,
                    decoration: InputDecoration(
                      labelText: _necesitaEnlace
                          ? 'Enlace'
                          : 'Nombre del archivo',
                      hintText: _necesitaEnlace
                          ? 'https://github.com/tu-proyecto'
                          : 'reporte_final.pdf',
                    ),
                    validator: (v) {
                      final texto = v?.trim() ?? '';
                      if (texto.isEmpty) return 'Este campo es obligatorio';
                      final uri = Uri.tryParse(texto);
                      if (_necesitaEnlace &&
                          (uri == null ||
                              !uri.scheme.startsWith('http') ||
                              uri.host.isEmpty)) {
                        return 'El enlace debe iniciar con http:// o https://';
                      }
                      return null;
                    },
                  ),
                const SizedBox(height: AppSpacing.lg),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md - 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.peligro,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(color: AppColors.peligro),
                          ),
                        ),
                      ],
                    ),
                  ),
                PrimaryButton(
                  texto: 'Guardar evidencia',
                  cargando: _guardando,
                  onPressed: _guardar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Recuadro para elegir la imagen de la captura y ver cuál se eligió.
class _SelectorCaptura extends StatelessWidget {
  final Uint8List? imagen;
  final bool error;
  final VoidCallback? onElegir;

  const _SelectorCaptura({
    required this.imagen,
    required this.error,
    required this.onElegir,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onElegir,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.primarioClaro,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: error ? AppColors.peligro : AppColors.primarioSuave,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: imagen != null
                ? Image.memory(imagen!, fit: BoxFit.cover)
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 36,
                        color: AppColors.primario,
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        'Elegir imagen',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primario,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (error)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xs, left: AppSpacing.md),
            child: Text(
              'Elige una imagen para la captura',
              style: TextStyle(fontSize: 12, color: AppColors.peligro),
            ),
          ),
      ],
    );
  }
}
