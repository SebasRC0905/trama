# Trama — Demuestra lo que sabes hacer

Aplicación móvil en Flutter que conecta los proyectos académicos de un estudiante
con las habilidades profesionales que demuestran, lo compara con un perfil laboral
de referencia y le sugiere acciones para seguir creciendo.

Proyecto final de **Programación Móvil · 9° B · UPMH** (Ruta B — problemática social).
Este repositorio corresponde a la **Etapa 1 (MVP con datos locales, sin Firebase)**.

## Cómo ejecutar

```bash
flutter pub get
flutter run          # en un emulador, dispositivo o Chrome
flutter test         # pruebas unitarias y de widgets
flutter analyze
```

## Cumplimiento de la Etapa 1

| Requisito | Dónde está |
| --- | --- |
| Flujo de entrada (Splash y Onboarding) | `features/onboarding/splash_screen.dart`, `onboarding_screen.dart` (3 páginas) |
| Navegación entre al menos 4 pantallas | 11 pantallas + barra inferior (`features/home/main_shell.dart`) |
| Listado con búsqueda y filtros | `features/projects/project_list_screen.dart` (búsqueda por nombre/tecnología, filtros Universidad/Personales/Destacados y orden) |
| Detalle que recibe argumentos | `ProjectDetailsScreen(proyecto: ...)` en `features/projects/project_details_screen.dart` |
| Estado compartido con Provider | `ProjectsProvider` (proyectos, destacados, evidencias), `ProfileProvider` (usuario y objetivo) y un `ProxyProvider2` que recalcula el `SkillsReport` |
| Tema global | `core/core_theme.dart` (`AppColors`, `AppSpacing`, `AppRadius`, `buildTramaTheme()`) |
| Componentes reutilizables propios | `core/widgets/`: `ProjectCard`, `TechChip`, `PrimaryButton`, `TramaNavigationBar`, `ProgressRing`, `SkillProgressTile`, `StatusBadge`, `SearchField`, `ProfileIcon`, `SectionTitle`, `EmptyState` |
| Assets propios en `pubspec.yaml` | `assets/images/` (logo, ilustraciones, avatar, portadas) y `assets/data/` (JSON) |
| Capa de datos con Model y Repository | `models/` y `repositories/` (contratos abstractos + implementación local) |

## Pantallas

1. **Splash** — carga los datos y muestra la marca.
2. **Onboarding** — 3 páginas con "Saltar".
3. **Selección de perfil** — objetivo profesional con buscador.
4. **Inicio** — preparación para el objetivo, datos rápidos, siguiente paso y proyectos destacados.
5. **Mis proyectos** — lista con búsqueda, filtros y orden; botón para agregar.
6. **Detalle del proyecto** — descripción, aportación, tecnologías, habilidades y evidencias (se pueden agregar).
7. **Mis habilidades** — dona por estado, filtros y nivel de cada habilidad.
8. **Comparación con perfil** — porcentaje de preparación, requisitos y "¿Cómo se calcula?".
9. **Sugerencias de mejora** — guías paso a paso para lo que falta.
10. **Registro de proyecto** — formulario con validación y vista previa de habilidades.
11. **Perfil de usuario** — editar perfil, objetivo, logros, acerca de y cerrar sesión.

## Estructura

```
lib/
├── main.dart                 # MultiProvider y elección de los repositorios
├── core/                     # tema y componentes reutilizables
├── models/                   # Project, Skill, CareerProfile, Suggestion, AppUser, análisis
├── repositories/             # contratos + implementación local (JSON en assets)
├── services/skill_analyzer.dart  # reglas de comparación (fuera de la interfaz)
├── providers/                # estado compartido (ChangeNotifier)
└── features/                 # pantallas: onboarding, home, projects, skills, profile
assets/
├── data/                     # projects.json, skills.json, profiles.json, suggestions.json, user.json
└── images/                   # logo, onboarding, avatar y portadas de proyectos
```

## Reglas de comparación (visibles en la app)

- Un proyecto **respalda** una habilidad si la tiene asociada o si usa una de sus
  tecnologías (por ejemplo, `MySQL` respalda *Bases de datos*).
- 0 proyectos → **por desarrollar** · 1 → **en desarrollo** (básico) · 2 → **demostrada**
  (intermedio) · 3 o más → avanzado.
- **Preparación** = (demostradas × 1 + en desarrollo × 0.5) ÷ requisitos del perfil.

Es una guía de autoevaluación: no es una certificación ni una probabilidad de contratación.
Los proyectos incluidos son **datos de ejemplo**.

## Etapa 2: conectar Firebase

La interfaz y los providers solo conocen los contratos `ProjectRepository` y
`ProfileRepository`. Para usar Firestore basta con crear las implementaciones y cambiar
dos líneas de `main.dart`:

```dart
// Etapa 1
final ProjectRepository proyectos = LocalProjectRepository();
final ProfileRepository perfil = LocalProfileRepository();

// Etapa 2
final ProjectRepository proyectos = FirebaseProjectRepository();
final ProfileRepository perfil = FirebaseProfileRepository();
```

Los modelos ya tienen `fromMap(id, data)` y `toMap()` con el formato de un documento
de Firestore, como en Vivero+.

## Equipo

| Integrante | Responsabilidad principal |
| --- | --- |
| Irving Geovanni Aguilar García | Flujo de entrada y catálogo de proyectos |
| Josué Martínez Rubio | Detalle de proyectos y evidencias |
| Sebastián Ruiz Cortes | Perfil de habilidades, comparación y estado compartido |

El uso de herramientas de IA está registrado en [AI_LOG.md](AI_LOG.md).
