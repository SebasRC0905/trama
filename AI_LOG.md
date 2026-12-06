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

## 2026-12-01 — Proyecto final (Firebase y funciones completas)

- **Herramienta:** Claude Code (modelo Claude Opus 5.5, Anthropic).
- **Solicitud:** completar el proyecto con lo que pide la rúbrica del proyecto final
  (autenticación, persistencia, CRUD, multimedia, validaciones, funcionalidad
  complementaria y APK), sin la presentación.
- **Qué hizo la IA:**
  - Creó el proyecto de Firebase `trama-upmh-9b` con la cuenta del equipo, registró las
    apps (Android, iOS y web), creó la base de Firestore, publicó `firestore.rules` y
    activó el acceso con correo y contraseña.
  - Agregó los repositorios de Firebase (`FirebaseAuthRepository`,
    `FirestoreProjectRepository`, `FirestoreProfileRepository`,
    `FirestoreMediaRepository`), las versiones en memoria para pruebas,
    `SessionProvider`, el CRUD completo en `ProjectsProvider` y la carga del usuario
    en `ProfileProvider`.
  - Agregó las pantallas de acceso (`AuthScreen`), edición de proyectos
    (`ProjectFormScreen`), el portafolio compartible (`PortfolioScreen`), la subida de
    imágenes y los permisos de Android e iOS.
  - Reescribió las pruebas (22 en total) y actualizó este registro y el README.
- **Verificación hecha:** `flutter analyze` sin problemas y 22 pruebas aprobadas. Con
  los emuladores locales de Firebase se probaron registro, objetivo, carga de ejemplos,
  crear/editar/eliminar un proyecto, sesión recordada, portafolio y cierre de sesión, y
  se comprobó que las reglas rechazan lecturas sin sesión.
- **No verificado:** la subida de imágenes en un teléfono real (solo con pruebas
  automáticas).
- **Nota del equipo:** la rúbrica de la Etapa 1 limita el uso de IA a fragmentos
  pequeños y no permite que redacte el README; el equipo debe revisar esta entrega con
  el docente.

## 2026-12-01 — Revisión del código y APK

- **Herramienta:** Claude Code (modelo Claude Opus 5.5, Anthropic), con varios agentes
  revisores en paralelo.
- **Solicitud:** instalar lo necesario y compilar el APK.
- **Qué hizo la IA:**
  - Instaló el NDK 28.2.13676358 de Android y compiló `app-release.apk`; lo instaló y
    abrió en un emulador Android (API 36) creado para la prueba.
  - Revisó el código con 4 revisores y 2 verificadores por hallazgo; se confirmaron 18
    defectos y se corrigieron:
    - escrituras de Firestore sin conexión que se trataban como error (duplicados y
      portadas borradas);
    - el inicio de sesión que no reintentaba una carga fallida;
    - la falta de regreso al acceso si la sesión termina sola;
    - las evidencias que se podían pisar con una copia vieja;
    - los errores ocultos detrás de la hoja de evidencias;
    - las imágenes huérfanas cuando falla el guardado.
  - Agregó 6 pruebas (28 en total).
- **Pendiente:** la foto tomada con la cámara se pierde si Android cierra la app por
  falta de memoria (documentado en el README).
