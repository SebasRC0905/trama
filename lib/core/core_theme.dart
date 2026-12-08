import 'package:flutter/material.dart';

// Colores de la app en un solo lugar. Si se cambia uno aquí, cambia en todas
// las pantallas (por eso no se escriben colores sueltos en los widgets).
class AppColors {
  static const Color primario = Color(0xFF4F46E5); // Índigo de la marca
  static const Color primarioClaro = Color(0xFFEEF0FF); // Fondos de chips
  static const Color primarioSuave = Color(0xFFDDE1FF); // Bordes y pistas
  static const Color acento = Color(0xFF38BDF8); // Cian del logo
  static const Color oscuro = Color(0xFF15134A); // Splash
  static const Color oscuroProfundo = Color(0xFF0B0A2E);
  static const Color textoPrincipal = Color(0xFF1E1B4B);
  static const Color textoSecundario = Color(0xFF6B7280);
  static const Color fondo = Color(0xFFF6F7FF);
  static const Color superficie = Colors.white;
  static const Color borde = Color(0xFFE6E8F5);
  static const Color exito = Color(0xFF22C55E);
  static const Color advertencia = Color(0xFFF59E0B);
  static const Color peligro = Color(0xFFEF4444);
}

// Medidas de espaciado estándar (márgenes y separaciones).
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

// Radios de las esquinas redondeadas.
class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
}

// Tema global de Material 3: define una sola vez cómo se ven los botones,
// campos de texto, barra inferior, avisos y diálogos de toda la app.
ThemeData buildTramaTheme() {
  final borde = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.md),
    borderSide: const BorderSide(color: AppColors.borde),
  );
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.fondo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primario,
      primary: AppColors.primario,
      surface: AppColors.superficie,
    ),
    // Barra superior sin sombra y con el fondo de la app.
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.fondo,
      foregroundColor: AppColors.textoPrincipal,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.textoPrincipal,
      ),
    ),
    // Tamaños y pesos de letra para títulos y textos.
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: AppColors.textoPrincipal,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.textoPrincipal,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textoPrincipal,
      ),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.textoSecundario),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.textoSecundario),
    ),
    // Botones principales: color índigo y esquinas redondeadas.
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.primarioSuave,
        disabledForegroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md + 2),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primario,
        side: const BorderSide(color: AppColors.primarioSuave, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    ),
    // Campos de texto: fondo blanco, borde suave y borde rojo cuando hay error.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.superficie,
      hintStyle: const TextStyle(color: Color(0xFFA0A3B8), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      border: borde,
      enabledBorder: borde,
      focusedBorder: borde.copyWith(
        borderSide: const BorderSide(color: AppColors.primario, width: 1.5),
      ),
      errorBorder: borde.copyWith(
        borderSide: const BorderSide(color: AppColors.peligro),
      ),
    ),
    // Barra de navegación inferior (Inicio, Proyectos, Habilidades, Perfil).
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.superficie,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.primarioClaro,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? AppColors.primario
              : AppColors.textoSecundario,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.primario
              : AppColors.textoSecundario,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primario,
      foregroundColor: Colors.white,
      shape: CircleBorder(),
    ),
    // Avisos flotantes de la parte inferior.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textoPrincipal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.superficie,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.superficie,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.borde, space: 1),
  );
}

/// Sombra suave que comparten las tarjetas de la app.
List<BoxShadow> sombraSuave() => [
  BoxShadow(
    color: AppColors.primario.withValues(alpha: 0.06),
    blurRadius: 16,
    offset: const Offset(0, 6),
  ),
];
