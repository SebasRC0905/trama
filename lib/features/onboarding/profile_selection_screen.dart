import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/core_theme.dart';
import '../../core/feedback.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/profile_icon.dart';
import '../../core/widgets/search_field.dart';
import '../../models/career_profile_model.dart';
import '../../providers/profile_provider.dart';
import '../home/main_shell.dart';

class ProfileSelectionScreen extends StatefulWidget {
  /// true después de crear la cuenta; false cuando el usuario cambia su
  /// objetivo desde su perfil.
  final bool primeraVez;

  const ProfileSelectionScreen({super.key, this.primeraVez = true});

  @override
  State<ProfileSelectionScreen> createState() => _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState extends State<ProfileSelectionScreen> {
  String _busqueda = '';
  String? _seleccionadoId;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _seleccionadoId = context.read<ProfileProvider>().objetivo?.id;
  }

  List<CareerProfile> _filtrar(List<CareerProfile> perfiles) {
    final texto = _busqueda.trim().toLowerCase();
    if (texto.isEmpty) return perfiles;
    return perfiles.where((p) {
      return p.nombre.toLowerCase().contains(texto) ||
          p.puesto.toLowerCase().contains(texto) ||
          p.resumen.toLowerCase().contains(texto);
    }).toList();
  }

  Future<void> _continuar() async {
    final provider = context.read<ProfileProvider>();
    final perfil = provider.perfilPorId(_seleccionadoId!);
    if (perfil == null) return;
    setState(() => _guardando = true);
    try {
      await provider.seleccionarObjetivo(perfil);
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        mostrarError(context, e);
      }
      return;
    }
    if (!mounted) return;
    if (widget.primeraVez) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainShell()),
        (route) => false,
      );
    } else {
      mostrarAviso(context, 'Tu objetivo ahora es ${perfil.puesto}');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final perfiles = _filtrar(context.watch<ProfileProvider>().perfiles);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¿Cuál es tu objetivo profesional?',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Selecciona el área que más te interesa para personalizar tu experiencia.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SearchField(
                    hint: 'Buscar perfiles...',
                    onChanged: (v) => setState(() => _busqueda = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: perfiles.isEmpty
                  ? const Center(child: Text('No hay perfiles con ese nombre'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      itemCount: perfiles.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md - 4),
                      itemBuilder: (context, i) {
                        final perfil = perfiles[i];
                        return _OpcionPerfil(
                          perfil: perfil,
                          seleccionado: perfil.id == _seleccionadoId,
                          onTap: () =>
                              setState(() => _seleccionadoId = perfil.id),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: PrimaryButton(
                texto: widget.primeraVez ? 'Continuar' : 'Guardar objetivo',
                cargando: _guardando,
                onPressed: _seleccionadoId == null ? null : _continuar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcionPerfil extends StatelessWidget {
  final CareerProfile perfil;
  final bool seleccionado;
  final VoidCallback onTap;

  const _OpcionPerfil({
    required this.perfil,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: seleccionado,
      button: true,
      child: Material(
        color: seleccionado ? AppColors.primarioClaro : AppColors.superficie,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(AppSpacing.md - 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(
                color: seleccionado ? AppColors.primario : AppColors.borde,
                width: seleccionado ? 1.8 : 1,
              ),
            ),
            child: Row(
              children: [
                ProfileIcon(icono: perfil.icono, seleccionado: seleccionado),
                const SizedBox(width: AppSpacing.md - 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        perfil.nombre,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textoPrincipal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        perfil.resumen,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: seleccionado ? 1 : 0,
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primario,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
