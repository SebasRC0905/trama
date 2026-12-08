import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/core_theme.dart';
import '../../core/feedback.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/user_avatar.dart';
import '../../models/skill_analysis_model.dart';
import '../../providers/profile_provider.dart';
import '../../providers/projects_provider.dart';
import '../../services/portfolio_service.dart';

/// Funcionalidad complementaria: arma un resumen del portafolio (objetivo,
/// habilidades demostradas y proyectos con sus enlaces) para compartirlo con
/// reclutadores o docentes.
class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  // Botón Compartir: abre el menú del sistema (WhatsApp, correo...) con share_plus.
  Future<void> _compartir(
    BuildContext context,
    String texto,
    String nombre,
  ) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: texto, subject: 'Portafolio de $nombre'),
      );
    } catch (e) {
      // Si el dispositivo no puede compartir, se copia el texto.
      await Clipboard.setData(ClipboardData(text: texto));
      if (context.mounted) {
        mostrarAviso(context, 'No se pudo compartir; el texto se copió.');
      }
    }
  }

  // Botón Copiar texto: pone el resumen en el portapapeles.
  Future<void> _copiar(BuildContext context, String texto) async {
    await Clipboard.setData(ClipboardData(text: texto));
    if (context.mounted) mostrarAviso(context, 'Portafolio copiado');
  }

  // Genera el resumen con PortfolioService a partir del usuario, sus proyectos
  // y el reporte de habilidades, y lo muestra en una tarjeta.
  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<ProfileProvider>().usuario;
    final proyectos = context.watch<ProjectsProvider>().proyectos;
    final reporte = context.watch<SkillsReport>();

    if (usuario == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi portafolio')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final texto = const PortfolioService().generarResumen(
      usuario: usuario,
      proyectos: proyectos,
      reporte: reporte,
    );
    final comparacion = reporte.comparacion;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi portafolio')),
      body: proyectos.isEmpty
          ? const EmptyState(
              icono: Icons.folder_open_rounded,
              titulo: 'Tu portafolio está vacío',
              mensaje:
                  'Registra al menos un proyecto para generar un resumen '
                  'que puedas compartir.',
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Row(
                  children: [
                    UserAvatar(usuario: usuario, radio: 28),
                    const SizedBox(width: AppSpacing.md - 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            usuario.nombre,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            comparacion == null
                                ? '${proyectos.length} proyectos'
                                : '${comparacion.perfil.puesto} · '
                                      '${comparacion.porcentajeEntero}% de preparación',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Este es el resumen que se compartirá. Incluye tus proyectos '
                  '(primero los destacados), tus habilidades y los enlaces de '
                  'tus evidencias.',
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.superficie,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.borde),
                  ),
                  child: SelectableText(
                    texto,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  texto: 'Compartir portafolio',
                  icono: Icons.share_rounded,
                  onPressed: () => _compartir(context, texto, usuario.nombre),
                ),
                const SizedBox(height: AppSpacing.md - 4),
                OutlinedButton.icon(
                  onPressed: () => _copiar(context, texto),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copiar texto'),
                ),
              ],
            ),
    );
  }
}
