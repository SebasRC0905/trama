import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trama/main.dart';
import 'package:trama/repositories/local_profile_repository.dart';
import 'package:trama/repositories/local_project_repository.dart';

/// Cada prueba usa su propio AssetBundle: el caché de rootBundle guardaría
/// futuros creados en la zona de una prueba anterior.
Widget _app() {
  final bundle = PlatformAssetBundle();
  return TramaApp(
    proyectos: LocalProjectRepository(bundle: bundle),
    perfil: LocalProfileRepository(bundle: bundle),
  );
}

/// Los assets se leen con E/S real, así que se deja correr el reloj real
/// hasta que el Splash termina de cargar y muestra "Comenzar".
Future<void> _esperarSplash(WidgetTester tester) async {
  for (var i = 0; i < 60 && find.text('Comenzar').evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

/// Toca una pestaña de la barra inferior (hay textos iguales en Inicio).
Future<void> _pestana(WidgetTester tester, String nombre) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(nombre),
    ),
  );
  await tester.pumpAndSettle();
}

/// Los filtros están en una fila con scroll horizontal.
Future<void> _chip(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

/// Abre la app y recorre Splash → Onboarding → Selección de perfil.
Future<void> _entrar(
  WidgetTester tester, {
  String perfil = 'Desarrollador Móvil',
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(_app());
  await _esperarSplash(tester);
  await tester.tap(find.text('Comenzar'));
  await tester.pumpAndSettle();

  expect(find.text('1 / 3'), findsOneWidget);
  await tester.tap(find.text('Saltar'));
  await tester.pumpAndSettle();

  expect(find.text('¿Cuál es tu objetivo profesional?'), findsOneWidget);
  await tester.tap(find.text(perfil));
  await tester.pump();
  await tester.tap(find.text('Continuar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el flujo de entrada lleva al inicio con la preparación', (
    tester,
  ) async {
    await _entrar(tester);

    expect(find.text('Hola, Alex'), findsOneWidget);
    expect(find.text('Desarrollador Móvil Jr.'), findsOneWidget);
    // 6 demostradas + 2 en desarrollo de 10 requisitos = 70 %.
    expect(find.text('70%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el onboarding avanza página por página', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app());
    await _esperarSplash(tester);
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Empezar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuál es tu objetivo profesional?'), findsOneWidget);
    // Sin perfil elegido no se puede continuar.
    final boton = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Continuar'),
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(boton.onPressed, isNull);
  });

  testWidgets('la lista de proyectos busca, filtra y abre el detalle', (
    tester,
  ) async {
    await _entrar(tester);
    await _pestana(tester, 'Proyectos');

    expect(find.text('6 proyectos'), findsOneWidget);
    await _chip(tester, 'Personales');
    expect(find.text('2 proyectos'), findsOneWidget);
    expect(find.text('Sistema de ventas'), findsNothing);

    await _chip(tester, 'Todos');
    await tester.enterText(find.byType(TextField), 'mysql');
    await tester.pumpAndSettle();
    expect(find.text('1 proyecto'), findsOneWidget);

    await tester.tap(find.text('Sistema de ventas'));
    await tester.pumpAndSettle();
    expect(find.text('Proyecto universitario'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Programación orientada a objetos'),
      200,
    );
    expect(find.text('Programación orientada a objetos'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Evidencias (0)'), 200);
    expect(find.textContaining('aún no tiene evidencias'), findsOneWidget);

    await tester.tap(find.byTooltip('Regresar'));
    await tester.pumpAndSettle();
    expect(find.text('Mis proyectos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('destacar un proyecto se refleja en el filtro de destacados', (
    tester,
  ) async {
    await _entrar(tester);
    await _pestana(tester, 'Proyectos');
    await _chip(tester, 'Destacados');
    expect(find.text('2 proyectos'), findsOneWidget);

    await _chip(tester, 'Todos');
    await tester.tap(find.text('Página web portafolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Destacar en mi portafolio'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Quitar de destacados'), findsOneWidget);
    await tester.tap(find.byTooltip('Regresar'));
    await tester.pumpAndSettle();

    await _chip(tester, 'Destacados');
    expect(find.text('3 proyectos'), findsOneWidget);
  });

  testWidgets('agregar un proyecto actualiza la lista y la preparación', (
    tester,
  ) async {
    await _entrar(tester);
    await _pestana(tester, 'Proyectos');
    await tester.tap(find.byTooltip('Agregar proyecto'));
    await tester.pumpAndSettle();

    // Sin datos, el formulario muestra los errores.
    await tester.scrollUntilVisible(
      find.text('Guardar proyecto'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Guardar proyecto'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Nombre del proyecto'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Escribe un nombre de al menos 3 caracteres'),
      findsOneWidget,
    );

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'App con pruebas');
    await tester.enterText(
      campos.at(1),
      'App de ejemplo con pruebas unitarias y de widgets.',
    );
    final buscador = find.widgetWithText(TextField, 'Buscar tecnologías...');
    await tester.enterText(buscador, 'flutter_test');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('respaldarás: Pruebas automatizadas'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Guardar proyecto'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Guardar proyecto'));
    await tester.pumpAndSettle();

    expect(find.text('7 proyectos'), findsOneWidget);
    expect(find.text('App con pruebas'), findsOneWidget);

    await _pestana(tester, 'Inicio');
    // Pruebas automatizadas pasa a "en desarrollo": 6 + 3 × 0.5 = 75 %.
    expect(find.text('75%'), findsOneWidget);
  });

  testWidgets('la comparación y las sugerencias muestran lo que falta', (
    tester,
  ) async {
    await _entrar(tester);
    await tester.tap(find.text('Ver comparación'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Tu preparación para'), findsOneWidget);
    expect(find.text('Pruebas automatizadas'), findsOneWidget);
    expect(find.text('Completada'), findsNWidgets(6));

    await tester.tap(find.text('Habilidades').last);
    await tester.pumpAndSettle();
    expect(find.text('Por desarrollar (2)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ver sugerencias de mejora'),
      300,
    );
    await tester.tap(find.text('Ver sugerencias de mejora'));
    await tester.pumpAndSettle();
    expect(find.text('Sugerencias para tu desarrollo'), findsOneWidget);
    expect(find.text('Pruebas automatizadas'), findsOneWidget);

    await tester.tap(find.text('Ver guía').first);
    await tester.pumpAndSettle();
    expect(find.text('Registrar un proyecto'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el perfil permite cambiar el objetivo y cerrar sesión', (
    tester,
  ) async {
    await _entrar(tester);
    await _pestana(tester, 'Perfil');
    expect(find.text('Alex Rivera'), findsOneWidget);

    await tester.tap(find.text('Mi objetivo profesional'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ciencia de Datos'));
    await tester.pump();
    await tester.tap(find.text('Guardar objetivo'));
    await tester.pumpAndSettle();
    expect(find.text('Analista de Datos Jr.'), findsOneWidget);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión').last);
    await _esperarSplash(tester);
    expect(find.text('Comenzar'), findsOneWidget);
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    // Sin objetivo vuelve a mostrar el onboarding.
    expect(find.text('1 / 3'), findsOneWidget);
  });
}
