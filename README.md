# Trama — Demuestra lo que sabes hacer

## 1. Identificación

| | |
| --- | --- |
| Proyecto | Trama |
| Integrantes | Irving Geovanni Aguilar García · Josué Martínez Rubio · Sebastián Ruiz Cortes |
| Grupo | 9° B · Programación Móvil · UPMH |
| Docente | Mtro. Mario Alberto Gea Pérez |
| Ruta | B — Problemática social |

## 2. Descripción

Durante la universidad los estudiantes hacen proyectos que demuestran habilidades
reales, pero rara vez los organizan como evidencias cuando buscan prácticas o su
primer empleo. **Trama** es una app móvil para estudiantes de últimos cuatrimestres y
recién egresados: registran sus proyectos con tecnologías y evidencias, la app agrupa
las habilidades que respaldan, las compara con un perfil profesional (por ejemplo,
*Desarrollador Móvil Jr.*) y sugiere acciones para cubrir lo que falta.

La comparación es una guía de autoevaluación con reglas visibles; no es una
certificación ni una probabilidad de contratación.

## 3. Funcionalidades

| Función | Estado |
| --- | --- |
| Registro, inicio y cierre de sesión con Firebase Authentication (correo y contraseña), recuperación de contraseña y sesión recordada | Terminada |
| CRUD de proyectos en Cloud Firestore: crear, consultar (en tiempo real), editar y eliminar con confirmación | Terminada |
| Evidencias por proyecto: repositorios y enlaces que se abren en el navegador, capturas que se pueden ampliar y documentos registrados por nombre de archivo. Se pueden agregar y quitar desde el detalle | Terminada |
| Imágenes: portada del proyecto, capturas de evidencias y foto de perfil desde cámara o galería, guardadas en Firestore | Terminada (ver decisión técnica) |
| Perfil del estudiante guardado en Firestore: nombre, carrera, foto y objetivo profesional | Terminada |
| Catálogo con búsqueda (nombre, descripción, tecnología), filtros (Universidad, Personales, Destacados) y orden | Terminada |
| Mis habilidades, comparación con el perfil (porcentaje de preparación) y sugerencias con guía paso a paso | Terminada |
| **Funcionalidad complementaria:** *Mi portafolio*, un resumen con objetivo, habilidades y proyectos (destacados primero, con enlaces) para compartir o copiar | Terminada |
| Proyectos de ejemplo cargables a la cuenta para explorar la app | Terminada |
| APK de la versión final (`app-release.apk`, 56 MB), probado en un emulador Android 16 (API 36) | Terminada |

**Flujo principal:** Splash → Onboarding → Registro o inicio de sesión → elegir objetivo
profesional → Inicio (preparación y siguiente paso) → Mis proyectos (agregar, editar,
eliminar, evidencias) → Mis habilidades → Comparación → Sugerencias → Mi portafolio.

Validaciones y errores: los formularios validan campos obligatorios, formato de correo,
longitud de contraseña, confirmación, enlaces `http(s)` y tamaño de imagen. Los errores
de Firebase se muestran en español (credenciales incorrectas, correo en uso, sin
conexión, permisos) y las pantallas muestran estados de carga, vacío y error con opción
de reintentar. Si la sesión termina (por ejemplo, porque se borró la cuenta), la app
regresa a la pantalla de acceso.

Sin conexión: Firestore guarda los cambios primero en el teléfono y los sube solo cuando
vuelve la red, así que crear o editar un proyecto sin internet no falla ni se duplica.

Limitación conocida: si Android cierra la app mientras la cámara está abierta (poca
memoria), la foto tomada se pierde y hay que volver a elegirla.

## 4. Tecnologías

- Flutter 3.47 / Dart 3.13
- Firebase: `firebase_core`, `firebase_auth`, `cloud_firestore`
- `provider` (estado), `image_picker` (cámara y galería), `share_plus` (compartir),
  `url_launcher` (abrir enlaces), `flutter_localizations` (textos en español)

## 5. Datos y arquitectura

```
usuarios/{uid}                  nombre, carrera, correo, objetivoId, fotoId
usuarios/{uid}/proyectos/{id}   nombre, descripcion, aportacion, fecha, tipo, tecnologias,
                                habilidades, evidencias[], destacado, imagenId, enlace
usuarios/{uid}/archivos/{id}    datos (bytes de la imagen), tipo, tamano
```

Las reglas de [firestore.rules](firestore.rules) solo permiten a cada usuario leer y
escribir su propio documento y sus subcolecciones.

**Decisión técnica — imágenes:** Firebase Storage exige el plan Blaze (de pago) en
proyectos nuevos. Como mecanismo equivalente, cada imagen se comprime al elegirla
(máximo 1080 px, calidad 70) y se guarda como documento en `archivos` (límite de
900 KB por imagen). Todo pasa por el contrato `MediaRepository`, así que cambiar a
Storage solo requiere otra implementación.

Los catálogos de referencia (perfiles profesionales, habilidades y guías) son datos
fijos del equipo y viven en `assets/data/*.json`.

```
lib/
├── main.dart          # inicializa Firebase y conecta repositorios con providers
├── core/              # tema, mensajes, selector de imágenes y widgets reutilizables
├── models/            # Project, Evidence, AppUser, Skill, CareerProfile, Suggestion...
├── repositories/      # contratos + implementaciones Firebase y en memoria (pruebas)
├── services/          # SkillAnalyzer (reglas), MediaService, PortfolioService
├── providers/         # SessionProvider, ProjectsProvider, ProfileProvider
└── features/          # auth, onboarding, home, projects, skills, portfolio, profile
```

Las pantallas solo usan providers; los providers usan contratos de repositorio. Las
pruebas (`test/`) reemplazan Firebase por repositorios en memoria.

## 6. Instalación y uso

Requisitos: Flutter 3.47 o superior, Android SDK y el NDK 28.2.13676358 (desde Android
Studio: *SDK Manager → SDK Tools → NDK (Side by side)*).

```bash
flutter pub get
flutter run
flutter test
```

El proyecto ya está conectado al proyecto de Firebase `trama-upmh-9b`
(`lib/firebase_options.dart` y `android/app/google-services.json`). Para generar el APK:

```bash
flutter build apk --release
```

El APK queda en `build/app/outputs/flutter-apk/app-release.apk`. Se instala copiándolo
al teléfono y abriéndolo (hay que permitir la instalación de apps de origen desconocido).

Para probar: crea una cuenta desde la app y, en *Mis proyectos*, toca
**Cargar proyectos de ejemplo**.

## 7. Evidencias

Pendiente: agregar capturas de las pantallas principales y de las pruebas.
`flutter test` ejecuta 28 pruebas automáticas (registro, inicio de sesión, CRUD,
filtros, comparación, portafolio, perfil, cierre de sesión inesperado, reintentos y
reglas de habilidades).

## Reglas de comparación

- Un proyecto **respalda** una habilidad si la tiene asociada o si usa una de sus
  tecnologías (por ejemplo, `MySQL` respalda *Bases de datos*).
- 0 proyectos → **por desarrollar** · 1 → **en desarrollo** (básico) · 2 → **demostrada**
  (intermedio) · 3 o más → avanzado.
- **Preparación** = (demostradas × 1 + en desarrollo × 0.5) ÷ requisitos del perfil.

El uso de herramientas de IA está registrado en [AI_LOG.md](AI_LOG.md).
