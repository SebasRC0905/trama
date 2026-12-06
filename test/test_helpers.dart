import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trama/main.dart';
import 'package:trama/models/project_model.dart';
import 'package:trama/models/session_user_model.dart';
import 'package:trama/models/user_model.dart';
import 'package:trama/repositories/local_catalog_repository.dart';
import 'package:trama/repositories/memory_auth_repository.dart';
import 'package:trama/repositories/memory_media_repository.dart';
import 'package:trama/repositories/memory_profile_repository.dart';
import 'package:trama/repositories/memory_project_repository.dart';

/// Repositorios en memoria que reemplazan a Firebase en las pruebas.
class Entorno {
  final auth = MemoryAuthRepository();
  final proyectos = MemoryProjectRepository();
  final perfil = MemoryProfileRepository();
  final media = MemoryMediaRepository();

  /// Estudiante con sesión guardada (como si ya hubiera entrado antes).
  static Future<Entorno> conSesion({
    String? objetivoId = 'movil_jr',
    List<Project> proyectos = const [],
  }) async {
    final entorno = Entorno();
    final sesion = await entorno.auth.registrar(
      nombre: 'Alex Rivera',
      correo: 'alex@ejemplo.com',
      contrasena: 'secreto123',
    );
    await entorno.perfil.guardarUsuario(
      AppUser(
        id: sesion.uid,
        nombre: 'Alex Rivera',
        carrera: 'Ingeniería en TI',
        correo: sesion.correo,
        objetivoId: objetivoId,
      ),
    );
    for (final p in proyectos) {
      await entorno.proyectos.agregarProyecto(sesion.uid, p);
    }
    return entorno;
  }

  SessionUser get sesion => auth.usuarioActual!;

  Widget app() {
    return TramaApp(
      auth: auth,
      proyectos: proyectos,
      perfil: perfil,
      media: media,
      // Un AssetBundle nuevo por prueba: el caché de rootBundle guardaría
      // futuros creados en la zona de una prueba anterior.
      catalogo: LocalCatalogRepository(bundle: PlatformAssetBundle()),
    );
  }
}

Future<void> abrir(WidgetTester tester, Entorno entorno) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  addTearDown(rootBundle.clear);
  await tester.pumpWidget(entorno.app());
}

/// Los assets se leen con E/S real: se deja correr el reloj real hasta que
/// aparece [finder].
Future<void> esperar(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
  expect(finder, findsWidgets);
}

/// Toca una pestaña de la barra inferior (hay textos iguales en Inicio).
Future<void> pestana(WidgetTester tester, String nombre) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(nombre),
    ),
  );
  await tester.pumpAndSettle();
}

/// Toca un chip de filtro de la fila con scroll horizontal.
Future<void> chip(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

/// Escribe en el campo de texto que tiene la etiqueta [etiqueta].
Future<void> escribir(
  WidgetTester tester,
  String etiqueta,
  String texto,
) async {
  await tester.enterText(find.widgetWithText(TextFormField, etiqueta), texto);
}

Project proyectoDePrueba({
  String nombre = 'App de prueba',
  List<String> tecnologias = const ['Flutter'],
  bool destacado = false,
}) {
  return Project(
    id: '',
    nombre: nombre,
    descripcion: 'Descripción del proyecto de prueba',
    fecha: DateTime(2024, 3, 15),
    tipo: ProjectType.universidad,
    rutaImagen: 'assets/images/projects/cover_movil.png',
    tecnologias: tecnologias,
    destacado: destacado,
  );
}
