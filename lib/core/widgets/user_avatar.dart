import 'package:flutter/material.dart';

import '../../models/user_model.dart';
import '../core_theme.dart';
import 'stored_image.dart';

/// Foto circular del estudiante (la subida por él o la ilustración por defecto).
class UserAvatar extends StatelessWidget {
  final AppUser? usuario;
  final double radio;

  const UserAvatar({super.key, required this.usuario, this.radio = 24});

  // Círculo con la foto subida (StoredImage) o el avatar por defecto.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: radio * 2,
      height: radio * 2,
      decoration: const BoxDecoration(
        color: AppColors.primarioClaro,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: StoredImage(
        imagenId: usuario?.fotoId,
        respaldo: AppUser.avatarPorDefecto,
        width: radio * 2,
        height: radio * 2,
      ),
    );
  }
}
