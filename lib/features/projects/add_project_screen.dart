import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/tech_chip.dart';
import '../../models/project_model.dart';
import '../../models/skill_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../../services/skill_analyzer.dart';

class AddProjectScreen extends StatefulWidget {
  /// Habilidad que se preselecciona al llegar desde una sugerencia.
  final String? habilidadSugerida;

  const AddProjectScreen({super.key, this.habilidadSugerida});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _descripcion = TextEditingController();
  final _aportacion = TextEditingController();
  final _enlace = TextEditingController();
  TextEditingController? _buscadorTecnologia;

  final List<String> _tecnologias = [];
  final Set<String> _habilidades = {};
  ProjectType _tipo = ProjectType.universidad;
  bool _intentoGuardar = false;
  bool _guardando = false;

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

  /// Proyecto con lo capturado hasta ahora; se usa para la vista previa y
  /// para guardar.
  Project _borrador() {
    final enlace = _enlace.text.trim();
    final esRepositorio =
        enlace.contains('github') || enlace.contains('gitlab');
    return Project(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      aportacion: _aportacion.text.trim(),
      fecha: DateTime.now(),
      tipo: _tipo,
      rutaImagen: Project.portadaPara(_tecnologias),
      enlace: enlace,
      tecnologias: List.of(_tecnologias),
      habilidades: _habilidades.toList(),
      evidencias: [
        if (enlace.isNotEmpty)
          Evidence(
            tipo: esRepositorio ? 'repositorio' : 'enlace',
            titulo: esRepositorio
                ? 'Repositorio del proyecto'
                : 'Enlace del proyecto',
            valor: enlace,
          ),
      ],
    );
  }

  Future<void> _guardar() async {
    setState(() => _intentoGuardar = true);
    final valido = _formKey.currentState!.validate();
    if (!valido || _tecnologias.isEmpty) return;

    setState(() => _guardando = true);
    final proyecto = _borrador();
    await context.read<ProjectsProvider>().agregar(proyecto);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${proyecto.nombre}" se guardó en tus proyectos'),
      ),
    );
    Navigator.pop(context, proyecto);
  }

  @override
  Widget build(BuildContext context) {
    final perfil = context.watch<ProfileProvider>();
    final respaldadas = const SkillAnalyzer()
        .habilidadesDe(_borrador(), perfil.habilidades)
        .map((h) => h.nombre)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Agregar nuevo proyecto')),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Etiqueta('Nombre del proyecto'),
              TextFormField(
                controller: _nombre,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Ej. App de recetas',
                ),
                validator: (v) => (v == null || v.trim().length < 3)
                    ? 'Escribe un nombre de al menos 3 caracteres'
                    : null,
              ),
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
              const _Etiqueta('Tu aportación (opcional)'),
              TextFormField(
                controller: _aportacion,
                minLines: 2,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: '¿Qué hiciste tú en este proyecto?',
                ),
              ),
              const _Etiqueta('Tecnologías utilizadas'),
              Autocomplete<String>(
                optionsBuilder: (valor) {
                  final texto = valor.text.trim().toLowerCase();
                  if (texto.isEmpty) return const Iterable<String>.empty();
                  return perfil.tecnologiasDisponibles.where(
                    (t) =>
                        t.toLowerCase().contains(texto) &&
                        !_tecnologias.contains(t),
                  );
                },
                onSelected: _agregarTecnologia,
                fieldViewBuilder: (context, controller, focusNode, onSubmit) {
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
                        onPressed: () => _agregarTecnologia(controller.text),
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
                        onDeleted: () => setState(() => _tecnologias.remove(t)),
                      ),
                  ],
                ),
              ],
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
              const _Etiqueta('Enlace (opcional)'),
              TextFormField(
                controller: _enlace,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  hintText: 'https://github.com/tu-proyecto',
                  helperText: 'Se guardará como evidencia del proyecto.',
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
              PrimaryButton(
                texto: 'Guardar proyecto',
                icono: Icons.check_rounded,
                cargando: _guardando,
                onPressed: _guardar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
