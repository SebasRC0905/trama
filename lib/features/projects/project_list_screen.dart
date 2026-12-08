import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/feedback.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/project_card.dart';
import '../../core/widgets/search_field.dart';
import '../../models/project_model.dart';
import '../../providers/projects_provider.dart';
import '../../services/sample_projects_service.dart';
import 'project_details_screen.dart';
import 'project_form_screen.dart';

// Las 3 formas de ordenar la lista.
enum _Orden { recientes, antiguos, alfabetico }

// Pantalla Mis proyectos: búsqueda, filtros, orden y botón para agregar.
class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  // Chips de filtro y estado de la pantalla (filtro, búsqueda, orden).
  static const _filtros = ['Todos', 'Universidad', 'Personales', 'Destacados'];

  String _filtro = 'Todos';
  String _busqueda = '';
  _Orden _orden = _Orden.recientes;
  bool _cargandoEjemplos = false;

  // Aplica el filtro elegido y la búsqueda, y después ordena el resultado.
  List<Project> _aplicarFiltros(List<Project> proyectos) {
    final texto = _busqueda.trim().toLowerCase();
    final resultado = proyectos.where((p) {
      final coincideFiltro = switch (_filtro) {
        'Universidad' => p.tipo == ProjectType.universidad,
        'Personales' => p.tipo == ProjectType.personal,
        'Destacados' => p.destacado,
        _ => true,
      };
      // Se busca por nombre, descripción y tecnologías ("flutter", "sql"...).
      final coincideBusqueda =
          texto.isEmpty ||
          p.nombre.toLowerCase().contains(texto) ||
          p.descripcion.toLowerCase().contains(texto) ||
          p.tecnologias.any((t) => t.toLowerCase().contains(texto));
      return coincideFiltro && coincideBusqueda;
    }).toList();
    // Ordena según la opción del menú.
    switch (_orden) {
      case _Orden.recientes:
        resultado.sort((a, b) => b.fecha.compareTo(a.fecha));
      case _Orden.antiguos:
        resultado.sort((a, b) => a.fecha.compareTo(b.fecha));
      case _Orden.alfabetico:
        resultado.sort(
          (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
        );
    }
    return resultado;
  }

  // Abre el detalle del proyecto tocado.
  void _abrirDetalle(Project proyecto) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProjectDetailsScreen(proyecto: proyecto),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProjectsProvider>();
    final proyectos = _aplicarFiltros(provider.proyectos);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis proyectos'),
        actions: [
          // Menú para ordenar: más recientes, más antiguos o por nombre.
          PopupMenuButton<_Orden>(
            tooltip: 'Ordenar',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _orden,
            onSelected: (orden) => setState(() => _orden = orden),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _Orden.recientes,
                child: Text('Más recientes'),
              ),
              PopupMenuItem(
                value: _Orden.antiguos,
                child: Text('Más antiguos'),
              ),
              PopupMenuItem(
                value: _Orden.alfabetico,
                child: Text('Nombre (A-Z)'),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            // Buscador por nombre, descripción o tecnología.
            child: SearchField(
              hint: 'Buscar proyectos o tecnologías...',
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                // Fila de chips de filtro con scroll horizontal.
                for (final filtro in _filtros)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(filtro),
                      selected: filtro == _filtro,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _filtro = filtro),
                      selectedColor: AppColors.primario,
                      backgroundColor: AppColors.superficie,
                      side: BorderSide(
                        color: filtro == _filtro
                            ? AppColors.primario
                            : AppColors.borde,
                      ),
                      shape: const StadiumBorder(),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: filtro == _filtro
                            ? Colors.white
                            : AppColors.textoPrincipal,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                proyectos.length == 1
                    ? '1 proyecto'
                    : '${proyectos.length} proyectos',
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ),
          Expanded(child: _contenido(provider, proyectos)),
        ],
      ),
      // Botón + para crear un proyecto nuevo (abre el formulario vacío).
      floatingActionButton: FloatingActionButton(
        tooltip: 'Agregar proyecto',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProjectFormScreen()),
        ),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  // Botón "Cargar proyectos de ejemplo": copia los 6 ejemplos a la cuenta.
  Future<void> _cargarEjemplos(ProjectsProvider provider) async {
    setState(() => _cargandoEjemplos = true);
    try {
      final ejemplos = await SampleProjectsService().obtenerEjemplos();
      await provider.cargarEjemplos(ejemplos);
      if (mounted) {
        mostrarAviso(
          context,
          'Se agregaron ${ejemplos.length} proyectos de ejemplo',
        );
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _cargandoEjemplos = false);
    }
  }

  // Decide qué mostrar: cargando, error con reintento, lista vacía,
  // búsqueda sin resultados o la lista de tarjetas.
  Widget _contenido(ProjectsProvider provider, List<Project> proyectos) {
    if (provider.cargando && provider.proyectos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return EmptyState(
        icono: Icons.cloud_off_rounded,
        titulo: 'No se pudieron cargar tus proyectos',
        mensaje: provider.error!,
        accion: OutlinedButton(
          onPressed: provider.reintentar,
          child: const Text('Reintentar'),
        ),
      );
    }
    if (provider.proyectos.isEmpty) {
      return EmptyState(
        icono: Icons.folder_open_rounded,
        titulo: 'Aún no tienes proyectos',
        mensaje:
            'Registra tu primer proyecto con el botón +. También puedes '
            'cargar algunos ejemplos para explorar la app.',
        accion: _cargandoEjemplos
            ? const CircularProgressIndicator()
            : OutlinedButton.icon(
                onPressed: () => _cargarEjemplos(provider),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Cargar proyectos de ejemplo'),
              ),
      );
    }
    if (proyectos.isEmpty) {
      return const EmptyState(
        icono: Icons.search_off_rounded,
        titulo: 'No se encontraron proyectos',
        mensaje: 'Prueba con otra búsqueda o cambia el filtro.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        96,
      ),
      itemCount: proyectos.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md - 4),
      itemBuilder: (context, i) => ProjectCard(
        proyecto: proyectos[i],
        onTap: () => _abrirDetalle(proyectos[i]),
      ),
    );
  }
}
