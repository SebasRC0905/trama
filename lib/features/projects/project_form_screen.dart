import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/feedback.dart';
import '../../core/image_picker_helper.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/stored_image.dart';
import '../../core/widgets/tech_chip.dart';
import '../../models/project_model.dart';
import '../../models/skill_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../../services/skill_analyzer.dart';

/// Formulario para crear un proyecto o editar uno existente.
// Formulario para CREAR (proyecto == null) o EDITAR (proyecto != null).
// habilidadSugerida llega desde una guía para dejar esa habilidad marcada.
class ProjectFormScreen extends StatefulWidget {
  /// Proyecto a editar; null para crear uno nuevo.
  final Project? proyecto;

  /// Habilidad que se preselecciona al llegar desde una sugerencia.
  final String? habilidadSugerida;

  const ProjectFormScreen({super.key, this.proyecto, this.habilidadSugerida});

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  // Controladores de los campos. Al editar se llenan con los datos actuales.
  late final _nombre = TextEditingController(text: widget.proyecto?.nombre);
  late final _descripcion = TextEditingController(
    text: widget.proyecto?.descripcion,
  );
  late final _aportacion = TextEditingController(
    text: widget.proyecto?.aportacion,
  );
  late final _enlace = TextEditingController(text: widget.proyecto?.enlace);
  TextEditingController? _buscadorTecnologia;

  // Copias editables de tecnologías y habilidades del proyecto.
  late final List<String> _tecnologias = [...?widget.proyecto?.tecnologias];
  late final Set<String> _habilidades = {...?widget.proyecto?.habilidades};
  late ProjectType _tipo = widget.proyecto?.tipo ?? ProjectType.universidad;
  late DateTime _fecha = widget.proyecto?.fecha ?? DateTime.now();

  // Portada: la que ya tenía, una nueva elegida o ninguna (la de assets).
  late String? _imagenActualId = widget.proyecto?.imagenId;
  Uint8List? _imagenNueva;

  // Banderas para mostrar errores y el estado de guardado.
  bool _intentoGuardar = false;
  bool _hayErrores = false;
  bool _guardando = false;

  bool get _esEdicion => widget.proyecto != null;

  // Si se abrió desde una sugerencia, agrega esa habilidad o tecnología.
  @override
  void initState() {
    super.initState();
    final id = widget.habilidadSugerida;
    if (id == null) return;
    final habilidad = context.read<ProfileProvider>().habilidadPorId(id);
    if (habilidad == null) return;
    if (habilidad.categoria == SkillCategory.tecnologia) {
      _tecnologias.add(habilidad.tecnologias.firstOrNull ?? habilidad.nombre);
    } else {
      _habilidades.add(habilidad.id);
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _aportacion.dispose();
    _enlace.dispose();
    super.dispose();
  }

  // Agrega una tecnología si no está repetida (sin importar mayúsculas).
  void _agregarTecnologia(String valor) {
    final texto = valor.trim();
    if (texto.isEmpty) return;
    final repetida = _tecnologias.any(
      (t) => t.toLowerCase() == texto.toLowerCase(),
    );
    setState(() {
      if (!repetida) _tecnologias.add(texto);
    });
    _buscadorTecnologia?.clear();
  }

  // Abre la cámara o la galería para elegir la portada.
  Future<void> _elegirPortada() async {
    try {
      final bytes = await elegirImagen(context);
      if (bytes != null) setState(() => _imagenNueva = bytes);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  // Quita la portada elegida y vuelve a la de assets.
  void _quitarPortada() => setState(() {
    _imagenNueva = null;
    _imagenActualId = null;
  });

  // Calendario: solo permite fechas desde 2010 hasta hoy (no futuras).
  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
      helpText: '¿Cuándo hiciste el proyecto?',
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  /// Proyecto con lo capturado hasta ahora; se usa para la vista previa y
  /// para guardar.
  Project _borrador() {
    final enlace = _enlace.text.trim();
    final base =
        widget.proyecto ??
        Project(
          id: '',
          nombre: '',
          descripcion: '',
          fecha: _fecha,
          tipo: _tipo,
          rutaImagen: '',
        );
    return base.copyWith(
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      aportacion: _aportacion.text.trim(),
      fecha: _fecha,
      tipo: _tipo,
      rutaImagen: Project.portadaPara(_tecnologias),
      enlace: enlace,
      tecnologias: List.of(_tecnologias),
      habilidades: _habilidades.toList(),
      evidencias: _esEdicion ? null : _evidenciaDelEnlace(enlace),
    );
  }

  // Al crear un proyecto, su enlace se guarda también como evidencia.
  List<Evidence> _evidenciaDelEnlace(String enlace) {
    if (enlace.isEmpty) return const [];
    final esRepositorio =
        enlace.contains('github') || enlace.contains('gitlab');
    return [
      Evidence(
        tipo: esRepositorio ? 'repositorio' : 'enlace',
        titulo: esRepositorio
            ? 'Repositorio del proyecto'
            : 'Enlace del proyecto',
        valor: enlace,
      ),
    ];
  }

  // Botón Guardar: valida el formulario y exige al menos una tecnología.
  // Si todo está bien, crea o actualiza el proyecto con ProjectsProvider.
  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    setState(() => _intentoGuardar = true);
    final valido = _formKey.currentState!.validate();
    if (!valido || _tecnologias.isEmpty) {
      setState(() => _hayErrores = true);
      return;
    }
    setState(() => _hayErrores = false);

    setState(() => _guardando = true);
    final provider = context.read<ProjectsProvider>();
    final proyecto = _borrador();
    try {
      // En edición se indica si cambió o se quitó la portada.
      if (_esEdicion) {
        await provider.actualizar(
          proyecto,
          nuevaImagen: _imagenNueva,
          quitarImagen: _imagenNueva == null && _imagenActualId == null,
        );
      } else {
        await provider.crear(proyecto, imagen: _imagenNueva);
      }
      if (!mounted) return;
      mostrarAviso(
        context,
        _esEdicion
            ? 'Cambios guardados'
            : '"${proyecto.nombre}" se guardó en tus proyectos',
      );
      // Regresa a la pantalla anterior avisando que se guardó.
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<ProfileProvider>();
    // Vista previa en vivo: qué habilidades respaldaría el proyecto con lo capturado.
    final respaldadas = const SkillAnalyzer()
        .habilidadesDe(_borrador(), perfil.habilidades)
        .map((h) => h.nombre)
        .toList();

    return PopScope(
      // No se puede salir mientras se guarda.
      // PopScope impide salir con la flecha mientras se guarda.
      canPop: !_guardando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _esEdicion ? 'Editar proyecto' : 'Agregar nuevo proyecto',
          ),
        ),
        // SingleChildScrollView (y no ListView) para que todos los campos sigan
        // montados: el Form solo valida los campos que existen en el árbol.
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Etiqueta('Portada (opcional)'),
                    _SelectorPortada(
                      imagenNueva: _imagenNueva,
                      imagenActualId: _imagenActualId,
                      respaldo: Project.portadaPara(_tecnologias),
                      onElegir: _guardando ? null : _elegirPortada,
                      onQuitar: _guardando ? null : _quitarPortada,
                    ),
                    // Nombre: obligatorio, de 3 a 60 caracteres.
                    const _Etiqueta('Nombre del proyecto'),
                    TextFormField(
                      controller: _nombre,
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        hintText: 'Ej. App de recetas',
                        counterText: '',
                      ),
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Escribe un nombre de al menos 3 caracteres'
                          : null,
                    ),
                    // Descripción: obligatoria, de 10 a 300 caracteres.
                    const _Etiqueta('Descripción'),
                    TextFormField(
                      controller: _descripcion,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 300,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Describe tu proyecto...',
                      ),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Describe el proyecto con al menos 10 caracteres'
                          : null,
                    ),
                    // Aportación personal: opcional, hasta 200 caracteres.
                    const _Etiqueta('Tu aportación (opcional)'),
                    TextFormField(
                      controller: _aportacion,
                      minLines: 2,
                      maxLines: 3,
                      maxLength: 200,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: '¿Qué hiciste tú en este proyecto?',
                      ),
                    ),
                    const _Etiqueta('Fecha de realización'),
                    _CampoFecha(
                      texto: Project.formatearFecha(_fecha),
                      onTap: _guardando ? null : _elegirFecha,
                    ),
                    // Autocomplete sugiere tecnologías del catálogo mientras se escribe;
                    // también se pueden agregar tecnologías nuevas con el botón +.
                    const _Etiqueta('Tecnologías utilizadas'),
                    Autocomplete<String>(
                      optionsBuilder: (valor) {
                        final texto = valor.text.trim().toLowerCase();
                        if (texto.isEmpty) {
                          return const Iterable<String>.empty();
                        }
                        return perfil.tecnologiasDisponibles.where(
                          (t) =>
                              t.toLowerCase().contains(texto) &&
                              !_tecnologias.contains(t),
                        );
                      },
                      onSelected: _agregarTecnologia,
                      fieldViewBuilder: (context, controller, focusNode, _) {
                        _buscadorTecnologia = controller;
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          textInputAction: TextInputAction.done,
                          onSubmitted: _agregarTecnologia,
                          decoration: InputDecoration(
                            hintText: 'Buscar tecnologías...',
                            prefixIcon: const Icon(Icons.search_rounded),
                            errorText: _intentoGuardar && _tecnologias.isEmpty
                                ? 'Agrega al menos una tecnología'
                                : null,
                            suffixIcon: IconButton(
                              tooltip: 'Agregar tecnología',
                              icon: const Icon(Icons.add_circle_rounded),
                              color: AppColors.primario,
                              onPressed: () =>
                                  _agregarTecnologia(controller.text),
                            ),
                          ),
                        );
                      },
                    ),
                    if (_tecnologias.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md - 4),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final t in _tecnologias)
                            TechChip(
                              texto: t,
                              onDeleted: () =>
                                  setState(() => _tecnologias.remove(t)),
                            ),
                        ],
                      ),
                    ],
                    // Chips para marcar las competencias que demuestra el proyecto.
                    const _Etiqueta('Habilidades que demuestra'),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final h in perfil.competencias)
                          FilterChip(
                            label: Text(h.nombre),
                            selected: _habilidades.contains(h.id),
                            onSelected: (activo) => setState(() {
                              activo
                                  ? _habilidades.add(h.id)
                                  : _habilidades.remove(h.id);
                            }),
                            selectedColor: AppColors.primarioClaro,
                            checkmarkColor: AppColors.primario,
                            backgroundColor: AppColors.superficie,
                            side: BorderSide(
                              color: _habilidades.contains(h.id)
                                  ? AppColors.primario
                                  : AppColors.borde,
                            ),
                            labelStyle: const TextStyle(fontSize: 12.5),
                          ),
                      ],
                    ),
                    if (respaldadas.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _VistaPrevia(habilidades: respaldadas),
                    ],
                    // Lista desplegable: universitario o personal.
                    const _Etiqueta('Tipo de proyecto'),
                    DropdownButtonFormField<ProjectType>(
                      isExpanded: true,
                      initialValue: _tipo,
                      items: [
                        for (final t in ProjectType.values)
                          DropdownMenuItem(value: t, child: Text(t.etiqueta)),
                      ],
                      onChanged: (v) => setState(() => _tipo = v ?? _tipo),
                    ),
                    // Enlace: si se escribe, debe empezar con http:// o https://.
                    const _Etiqueta('Enlace (opcional)'),
                    TextFormField(
                      controller: _enlace,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        hintText: 'https://github.com/tu-proyecto',
                        helperText: _esEdicion
                            ? null
                            : 'Se guardará como evidencia del proyecto.',
                      ),
                      validator: (v) {
                        final texto = v?.trim() ?? '';
                        if (texto.isEmpty) return null;
                        final uri = Uri.tryParse(texto);
                        final valido =
                            uri != null &&
                            (uri.scheme == 'http' || uri.scheme == 'https') &&
                            uri.host.isNotEmpty;
                        return valido
                            ? null
                            : 'Escribe un enlace válido (https://...)';
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    // Aviso junto al botón: un SnackBar flotante lo taparía.
                    if (_hayErrores)
                      const Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.md - 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.peligro,
                              size: 20,
                            ),
                            SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Revisa los campos marcados en rojo.',
                                style: TextStyle(color: AppColors.peligro),
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Botón final: Guardar proyecto o Guardar cambios.
                    PrimaryButton(
                      texto: _esEdicion
                          ? 'Guardar cambios'
                          : 'Guardar proyecto',
                      icono: Icons.check_rounded,
                      cargando: _guardando,
                      onPressed: _guardar,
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

// Título pequeño encima de cada campo.
class _Etiqueta extends StatelessWidget {
  final String texto;
  const _Etiqueta(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.md + 2,
        bottom: AppSpacing.sm,
      ),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textoPrincipal,
        ),
      ),
    );
  }
}

// Vista de la portada con botones para agregar, cambiar o quitar la imagen.
class _SelectorPortada extends StatelessWidget {
  final Uint8List? imagenNueva;
  final String? imagenActualId;
  final String respaldo;
  final VoidCallback? onElegir;
  final VoidCallback? onQuitar;

  const _SelectorPortada({
    required this.imagenNueva,
    required this.imagenActualId,
    required this.respaldo,
    required this.onElegir,
    required this.onQuitar,
  });

  @override
  Widget build(BuildContext context) {
    final tieneImagen = imagenNueva != null || imagenActualId != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imagenNueva != null)
              Image.memory(imagenNueva!, fit: BoxFit.cover)
            else
              StoredImage(imagenId: imagenActualId, respaldo: respaldo),
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: Row(
                children: [
                  if (tieneImagen) ...[
                    _BotonImagen(
                      icono: Icons.delete_outline_rounded,
                      texto: 'Quitar',
                      onPressed: onQuitar,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  _BotonImagen(
                    icono: Icons.add_a_photo_outlined,
                    texto: tieneImagen ? 'Cambiar' : 'Agregar foto',
                    onPressed: onElegir,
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

class _BotonImagen extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback? onPressed;

  const _BotonImagen({
    required this.icono,
    required this.texto,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textoPrincipal,
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
      ),
      icon: Icon(icono, size: 18),
      label: Text(texto),
    );
  }
}

// Campo tocable que muestra el mes y año y abre el calendario.
class _CampoFecha extends StatelessWidget {
  final String texto;
  final VoidCallback? onTap;

  const _CampoFecha({required this.texto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InputDecorator(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.calendar_today_rounded),
          suffixIcon: Icon(Icons.expand_more_rounded),
        ),
        child: Text(
          texto,
          style: const TextStyle(color: AppColors.textoPrincipal),
        ),
      ),
    );
  }
}

// Recuadro verde con las habilidades que respaldará el proyecto.
class _VistaPrevia extends StatelessWidget {
  final List<String> habilidades;
  const _VistaPrevia({required this.habilidades});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md - 4),
      decoration: BoxDecoration(
        color: AppColors.exito.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.auto_awesome_rounded,
            size: 18,
            color: AppColors.exito,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Con este proyecto respaldarás: ${habilidades.join(' · ')}',
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppColors.textoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
