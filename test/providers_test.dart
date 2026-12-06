import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:trama/core/app_exception.dart';
import 'package:trama/models/project_model.dart';
import 'package:trama/models/session_user_model.dart';
import 'package:trama/models/skill_analysis_model.dart';
import 'package:trama/models/user_model.dart';
import 'package:trama/providers/profile_provider.dart';
import 'package:trama/providers/projects_provider.dart';
import 'package:trama/repositories/catalog_repository.dart';
import 'package:trama/repositories/memory_auth_repository.dart';
import 'package:trama/repositories/memory_media_repository.dart';
import 'package:trama/repositories/memory_profile_repository.dart';
import 'package:trama/repositories/memory_project_repository.dart';
import 'package:trama/models/career_profile_model.dart';
import 'package:trama/models/skill_model.dart';
import 'package:trama/models/suggestion_model.dart';
import 'package:trama/services/media_service.dart';
import 'package:trama/services/portfolio_service.dart';

import 'test_helpers.dart';

class _CatalogoVacio implements CatalogRepository {
  @override
  Future<List<CareerProfile>> obtenerPerfiles() async => [];
  @override
  Future<List<Skill>> obtenerHabilidades() async => [];
  @override
  Future<List<Suggestion>> obtenerGuias() async => [];
}

/// Perfil que falla las primeras [fallas] lecturas (red inestable).
class _PerfilInestable extends MemoryProfileRepository {
  int fallas;
  _PerfilInestable(this.fallas);

  @override
  Future<AppUser?> obtenerUsuario(String uid) async {
    if (fallas > 0) {
      fallas--;
      throw const AppException('El servicio no está disponible.');
    }
    return super.obtenerUsuario(uid);
  }
}

/// Proyectos cuya actualización siempre falla (por ejemplo, sin permiso).
class _ProyectosSinPermiso extends MemoryProjectRepository {
  @override
  Future<void> actualizarProyecto(String uid, Project proyecto) async {
    throw const AppException('No tienes permiso para esta acción.');
  }
}

void main() {
  group('ProjectsProvider', () {
    late MemoryMediaRepository archivos;
    late ProjectsProvider provider;

    setUp(() async {
      archivos = MemoryMediaRepository();
      provider = ProjectsProvider(
        MemoryProjectRepository(),
        MediaService(archivos, uidActual: () => 'u1'),
      )..actualizarSesion('u1');
      await pumpEventQueue();
    });

    test(
      'crea, actualiza la portada, agrega evidencia y elimina todo',
      () async {
        final creado = await provider.crear(
          proyectoDePrueba(),
          imagen: Uint8List(10),
        );
        await pumpEventQueue();
        expect(provider.cantidad, 1);
        expect(archivos.archivos.keys, [creado.imagenId]);

        // Al cambiar la portada se borra la anterior.
        await provider.actualizar(
          provider.proyectos.first.copyWith(nombre: 'Nuevo nombre'),
          nuevaImagen: Uint8List(5),
        );
        await pumpEventQueue();
        expect(provider.proyectos.first.nombre, 'Nuevo nombre');
        expect(archivos.archivos, hasLength(1));
        expect(archivos.archivos.containsKey(creado.imagenId), isFalse);

        await provider.agregarEvidencia(
          provider.proyectos.first,
          const Evidence(tipo: 'captura', titulo: 'Pantalla', valor: 'Imagen'),
          imagen: Uint8List(3),
        );
        await pumpEventQueue();
        expect(provider.proyectos.first.evidencias.single.tieneImagen, isTrue);
        expect(archivos.archivos, hasLength(2));

        // Eliminar el proyecto borra su portada y las imágenes de evidencias.
        await provider.eliminar(provider.proyectos.first);
        await pumpEventQueue();
        expect(provider.cantidad, 0);
        expect(archivos.archivos, isEmpty);
      },
    );

    test('quitar una evidencia borra su imagen', () async {
      await provider.crear(proyectoDePrueba());
      await pumpEventQueue();
      await provider.agregarEvidencia(
        provider.proyectos.first,
        const Evidence(tipo: 'captura', titulo: 'Pantalla', valor: 'Imagen'),
        imagen: Uint8List(3),
      );
      await pumpEventQueue();
      final proyecto = provider.proyectos.first;
      await provider.eliminarEvidencia(proyecto, proyecto.evidencias.single);
      await pumpEventQueue();
      expect(provider.proyectos.first.evidencias, isEmpty);
      expect(archivos.archivos, isEmpty);
    });

    test('rechaza imágenes demasiado grandes con un mensaje claro', () async {
      expect(
        () =>
            provider.crear(proyectoDePrueba(), imagen: Uint8List(1024 * 1024)),
        throwsA(
          isA<AppException>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('900 KB'),
          ),
        ),
      );
    });

    test('sin sesión no permite guardar y la lista queda vacía', () async {
      await provider.crear(proyectoDePrueba());
      await pumpEventQueue();
      provider.actualizarSesion(null);
      await pumpEventQueue();
      expect(provider.proyectos, isEmpty);
      expect(
        () => provider.crear(proyectoDePrueba()),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('Correcciones de la revisión', () {
    test('dos evidencias seguidas con una copia vieja no se pisan', () async {
      final provider = ProjectsProvider(
        MemoryProjectRepository(),
        MediaService(MemoryMediaRepository(), uidActual: () => 'u1'),
      )..actualizarSesion('u1');
      await pumpEventQueue();
      await provider.crear(proyectoDePrueba());
      await pumpEventQueue();
      final copiaVieja = provider.proyectos.first;

      await provider.agregarEvidencia(
        copiaVieja,
        const Evidence(tipo: 'enlace', titulo: 'Uno', valor: 'https://a.mx'),
      );
      await pumpEventQueue();
      await provider.agregarEvidencia(
        copiaVieja,
        const Evidence(tipo: 'enlace', titulo: 'Dos', valor: 'https://b.mx'),
      );
      await pumpEventQueue();
      expect(provider.proyectos.first.evidencias.map((e) => e.titulo), [
        'Uno',
        'Dos',
      ]);
    });

    test('si guardar falla, la imagen subida se borra', () async {
      final archivos = MemoryMediaRepository();
      final repo = _ProyectosSinPermiso();
      final provider = ProjectsProvider(
        repo,
        MediaService(archivos, uidActual: () => 'u1'),
      )..actualizarSesion('u1');
      await pumpEventQueue();
      await repo.agregarProyecto('u1', proyectoDePrueba());
      await pumpEventQueue();

      await expectLater(
        provider.agregarEvidencia(
          provider.proyectos.first,
          const Evidence(tipo: 'captura', titulo: 'Pantalla', valor: 'Imagen'),
          imagen: Uint8List(3),
        ),
        throwsA(isA<AppException>()),
      );
      expect(archivos.archivos, isEmpty);
    });

    test('un inicio de sesión reintenta la carga de datos que falló', () async {
      final repo = _PerfilInestable(1);
      final perfil = ProfileProvider(
        _CatalogoVacio(),
        repo,
        MediaService(MemoryMediaRepository(), uidActual: () => 'u1'),
      );
      const sesion = SessionUser(uid: 'u1', correo: 'ana@correo.com');

      await perfil.prepararSesion(sesion);
      expect(perfil.error, isNotNull);
      expect(perfil.usuario, isNull);

      // La red vuelve y el usuario intenta de nuevo con la misma cuenta.
      await perfil.prepararSesion(sesion);
      expect(perfil.error, isNull);
      expect(perfil.usuario!.correo, 'ana@correo.com');
    });

    test('el registro muestra el error real si no cargan los datos', () async {
      final perfil = ProfileProvider(
        _CatalogoVacio(),
        _PerfilInestable(1),
        MediaService(MemoryMediaRepository(), uidActual: () => 'u1'),
      );
      expect(
        () => perfil.completarRegistro(
          const SessionUser(uid: 'u1', correo: 'ana@correo.com'),
          nombre: 'Ana',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.mensaje,
            'mensaje',
            'El servicio no está disponible.',
          ),
        ),
      );
    });

    test('sin sesión, una imagen no queda guardada como vacía', () async {
      String? uid;
      final archivos = MemoryMediaRepository();
      final media = MediaService(archivos, uidActual: () => uid);
      expect(await media.imagen('img1'), isNull);
      uid = 'u1';
      archivos.archivos['img1'] = Uint8List(4);
      expect(await media.imagen('img1'), hasLength(4));
    });
  });

  group('ProfileProvider', () {
    test(
      'en el primer inicio de sesión crea el documento del usuario',
      () async {
        final repo = MemoryProfileRepository();
        final perfil = ProfileProvider(
          _CatalogoVacio(),
          repo,
          MediaService(MemoryMediaRepository(), uidActual: () => 'u9'),
        );
        perfil.actualizarSesion(
          const SessionUser(uid: 'u9', correo: 'nuevo@correo.com'),
        );
        await perfil.esperarUsuario();
        expect(perfil.usuario!.nombre, 'nuevo');
        expect((await repo.obtenerUsuario('u9'))!.correo, 'nuevo@correo.com');

        await perfil.actualizarUsuario(nombre: 'Nuevo Usuario');
        expect((await repo.obtenerUsuario('u9'))!.nombre, 'Nuevo Usuario');
      },
    );
  });

  group('MemoryAuthRepository', () {
    test('no permite registrar dos veces el mismo correo', () async {
      final auth = MemoryAuthRepository();
      await auth.registrar(
        nombre: 'A',
        correo: 'a@b.com',
        contrasena: '123456',
      );
      expect(
        () => auth.registrar(
          nombre: 'A',
          correo: 'A@b.com',
          contrasena: '123456',
        ),
        throwsA(
          isA<AppException>().having(
            (e) => e.mensaje,
            'mensaje',
            'Ya existe una cuenta con ese correo.',
          ),
        ),
      );
    });
  });

  test('PortfolioService pone primero los destacados e incluye enlaces', () {
    const usuario = AppUser(
      id: 'u1',
      nombre: 'Ana López',
      carrera: 'Ingeniería en TI',
      correo: 'ana@correo.com',
    );
    final proyectos = [
      proyectoDePrueba(nombre: 'Normal'),
      proyectoDePrueba(
        nombre: 'Estrella',
        destacado: true,
      ).copyWith(enlace: 'https://github.com/ana/estrella'),
    ];
    final texto = const PortfolioService().generarResumen(
      usuario: usuario,
      proyectos: proyectos,
      reporte: const SkillsReport(),
    );
    expect(texto, startsWith('Portafolio de Ana López'));
    expect(texto.indexOf('Estrella'), lessThan(texto.indexOf('Normal')));
    expect(texto, contains('https://github.com/ana/estrella'));
    expect(texto, contains('Proyectos (2)'));
  });
}
