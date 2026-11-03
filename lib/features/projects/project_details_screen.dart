import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/tech_chip.dart';
import '../../models/project_model.dart';
import '../../models/skill_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../../services/skill_analyzer.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final Project proyecto;

  const ProjectDetailsScreen({super.key, required this.proyecto});

  @override
  Widget build(BuildContext context) {
    // Se recibe el proyecto como argumento, pero se lee la versión más
    // reciente del provider para reflejar si se destacó o se agregó evidencia.
    final provider = context.watch<ProjectsProvider>();
    final actual = provider.buscarPorId(proyecto.id) ?? proyecto;
    final perfil = context.watch<ProfileProvider>();
    const analizador = SkillAnalyzer();
    final competencias = analizador
        .habilidadesDe(actual, perfil.habilidades)
        .where((h) => h.categoria == SkillCategory.competencia)
        .toList();
    final objetivo = perfil.objetivo;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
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
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: _BotonCircular(
                  icono: actual.destacado
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: actual.destacado ? AppColors.advertencia : null,
                  tooltip: actual.destacado
                      ? 'Quitar de destacados'
                      : 'Destacar en mi portafolio',
                  onPressed: () => provider.alternarDestacado(actual.id),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'proyecto-${actual.id}',
                child: Image.asset(actual.rutaImagen, fit: BoxFit.cover),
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
                  actual.nombre,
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
                        Text(actual.fechaTexto),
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
                        actual.tipo.etiqueta,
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
                  _Impacto(
                    cubiertos: analizador.requisitosQueRespalda(
                      actual,
                      objetivo,
                      perfil.habilidades,
                    ),
                    total: objetivo.requisitos.length,
                    puesto: objetivo.puesto,
                  ),
                ],
                const _Titulo('Descripción'),
                Text(actual.descripcion, style: const TextStyle(height: 1.6)),
                if (actual.aportacion.isNotEmpty) ...[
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
                            actual.aportacion,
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
                const _Titulo('Tecnologías'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final t in actual.tecnologias) TechChip(texto: t),
                  ],
                ),
                const _Titulo('Habilidades que demuestra'),
                if (competencias.isEmpty)
                  const Text(
                    'Este proyecto aún no tiene habilidades asociadas.',
                  )
                else
                  for (final h in competencias)
                    _FilaHabilidad(nombre: h.nombre),
                _Titulo(
                  'Evidencias (${actual.evidencias.length})',
                  accion: TextButton.icon(
                    onPressed: () => _agregarEvidencia(context, actual),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Agregar'),
                  ),
                ),
                if (actual.evidencias.isEmpty)
                  const _SinEvidencias()
                else
                  for (final e in actual.evidencias)
                    _FilaEvidencia(evidencia: e),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _agregarEvidencia(BuildContext context, Project proyecto) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FormularioEvidencia(proyectoId: proyecto.id),
    );
  }
}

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

IconData _iconoEvidencia(String tipo) => switch (tipo) {
  'repositorio' => Icons.code_rounded,
  'enlace' => Icons.link_rounded,
  'captura' => Icons.image_outlined,
  'documento' => Icons.description_outlined,
  _ => Icons.attach_file_rounded,
};

class _FilaEvidencia extends StatelessWidget {
  final Evidence evidencia;
  const _FilaEvidencia({required this.evidencia});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: evidencia.valor));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    evidencia.esEnlace
                        ? 'Enlace copiado al portapapeles'
                        : 'Nombre del archivo copiado',
                  ),
                ),
              );
          },
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md - 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.borde),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primarioClaro,
                    borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                  ),
                  child: Icon(
                    _iconoEvidencia(evidencia.tipo),
                    size: 20,
                    color: AppColors.primario,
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
                        evidencia.valor,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.copy_rounded,
                  size: 18,
                  color: AppColors.textoSecundario,
                  semanticLabel: 'Copiar',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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

class _FormularioEvidencia extends StatefulWidget {
  final String proyectoId;
  const _FormularioEvidencia({required this.proyectoId});

  @override
  State<_FormularioEvidencia> createState() => _FormularioEvidenciaState();
}

class _FormularioEvidenciaState extends State<_FormularioEvidencia> {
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

  @override
  void dispose() {
    _titulo.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final evidencia = Evidence(
      tipo: _tipo,
      titulo: _titulo.text.trim(),
      valor: _valor.text.trim(),
    );
    final messenger = ScaffoldMessenger.of(context);
    await context.read<ProjectsProvider>().agregarEvidencia(
      widget.proyectoId,
      evidencia,
    );
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Evidencia agregada')));
  }

  @override
  Widget build(BuildContext context) {
    final necesitaEnlace = _tipo == 'repositorio' || _tipo == 'enlace';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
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
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: [
                for (final e in _tipos.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _tipo = v ?? _tipo),
            ),
            const SizedBox(height: AppSpacing.md - 4),
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(
                labelText: 'Título',
                hintText: 'Ej. Repositorio en GitHub',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe un título' : null,
            ),
            const SizedBox(height: AppSpacing.md - 4),
            TextFormField(
              controller: _valor,
              keyboardType: necesitaEnlace
                  ? TextInputType.url
                  : TextInputType.text,
              decoration: InputDecoration(
                labelText: necesitaEnlace ? 'Enlace' : 'Nombre del archivo',
                hintText: necesitaEnlace
                    ? 'https://github.com/tu-proyecto'
                    : 'captura_pantalla.png',
              ),
              validator: (v) {
                final texto = v?.trim() ?? '';
                if (texto.isEmpty) return 'Este campo es obligatorio';
                if (necesitaEnlace && !texto.startsWith('http')) {
                  return 'El enlace debe iniciar con http:// o https://';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(texto: 'Guardar evidencia', onPressed: _guardar),
          ],
        ),
      ),
    );
  }
}
