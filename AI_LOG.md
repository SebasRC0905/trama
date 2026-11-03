# Registro de uso de IA (AI_LOG)

Registro del apoyo de inteligencia artificial en el proyecto Trama, conforme a la
rúbrica del curso. El equipo debe revisar, entender y poder explicar todo el código
antes de entregarlo.

## 2026-11-03 — Generación del MVP de la Etapa 1

- **Herramienta:** Claude Code (modelo Claude Opus 5.5, Anthropic).
- **Solicitud:** crear la app Flutter de Trama a partir de la propuesta del equipo
  (PDF), los mockups de las pantallas y los requisitos de la Etapa 1, siguiendo el
  estilo de la app Vivero+ del curso.
- **Qué generó la IA:**
  - Proyecto Flutter con la estructura `core / models / repositories / services /
    providers / features`.
  - Modelos, repositorios abstractos con implementación local (JSON en `assets/data`),
    `ProjectsProvider`, `ProfileProvider` y el servicio `SkillAnalyzer` con las
    reglas de comparación.
  - Las pantallas de los mockups (Splash, Onboarding, Selección de perfil, Inicio,
    Mis proyectos, Detalle, Mis habilidades, Comparación, Sugerencias, Registro de
    proyecto y Perfil), el tema global y los componentes reutilizables.
  - Los datos de ejemplo (proyectos, habilidades, perfiles y guías).
  - Las imágenes propias (logo, ilustraciones, avatar, portadas e iconos de la app),
    dibujadas con un script de Python (Pillow); no se usaron imágenes de terceros.
  - Pruebas unitarias (`test/skill_analyzer_test.dart`) y de flujo
    (`test/app_flow_test.dart`).
- **Verificación hecha:** `flutter analyze` sin problemas, las 13 pruebas pasan y se
  revisó la app compilada para web en tamaño de celular.
- **Pendiente para el equipo:**
  - Leer y explicar cada archivo; ajustar textos, datos de ejemplo y reglas según su
    investigación.
  - Probar en un dispositivo o emulador Android.
  - Agregar aquí cualquier uso posterior de IA (fecha, herramienta, qué se pidió y
    qué se modificó).
