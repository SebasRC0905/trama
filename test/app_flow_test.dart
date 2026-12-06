import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trama/services/sample_projects_service.dart';

import 'test_helpers.dart';

Future<Entorno> _conEjemplos(WidgetTester tester) async {
  final ejemplos = await tester.runAsync(
    () =>
        SampleProjectsService(bundle: PlatformAssetBundle()).obtenerEjemplos(),
  );
  return Entorno.conSesion(proyectos: ejemplos!);
}

Future<void> _irAlAcceso(WidgetTester tester) async {
  await esperar(tester, find.text('Comenzar'));
  await tester.tap(find.text('Comenzar'));
  await tester.pumpAndSettle();
  expect(find.text('1 / 3'), findsOneWidget);
  await tester.tap(find.text('Saltar'));
  await tester.pumpAndSettle();
  expect(find.text('Qué gusto verte'), findsOneWidget);
}

void main() {
  testWidgets(
    'registro: valida los campos, crea la cuenta y pide el objetivo',
    (tester) async {
      final entorno = Entorno();
      await abrir(tester, entorno);
      await _irAlAcceso(tester);

      await tester.tap(find.text('Registrarse'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();
      expect(find.text('Escribe tu nombre (mínimo 3 letras)'), findsOneWidget);
      expect(find.text('Escribe tu correo'), findsOneWidget);

      await escribir(tester, 'Nombre completo', 'Ana López');
      await escribir(tester, 'Correo electrónico', 'ana@correo');
      await escribir(tester, 'Contraseña', '123');
      await escribir(tester, 'Confirmar contraseña', '124');
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();
      expect(find.text('El correo no es válido'), findsOneWidget);
      expect(
        find.text('La contraseña debe tener al menos 6 caracteres'),
        findsOneWidget,
      );
      expect(find.text('Las contraseñas no coinciden'), findsOneWidget);

      await escribir(tester, 'Correo electrónico', 'ana@correo.com');
      await escribir(tester, 'Contraseña', 'secreto123');
      await escribir(tester, 'Confirmar contraseña', 'secreto123');
      await tester.tap(find.text('Crear cuenta'));
      await esperar(tester, find.text('¿Cuál es tu objetivo profesional?'));

      final usuario = await entorno.perfil.obtenerUsuario(entorno.sesion.uid);
      expect(usuario!.nombre, 'Ana López');
      expect(usuario.correo, 'ana@correo.com');

      await tester.tap(find.text('Desarrollador Móvil'));
      await tester.pump();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('Hola, Ana'), findsOneWidget);
      final guardado = await entorno.perfil.obtenerUsuario(entorno.sesion.uid);
      expect(guardado!.objetivoId, 'movil_jr');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('inicio de sesión: avisa del error y después entra', (
    tester,
  ) async {
    final entorno = await Entorno.conSesion();
    await entorno.auth.cerrarSesion();
    await abrir(tester, entorno);
    await _irAlAcceso(tester);

    await escribir(tester, 'Correo electrónico', 'alex@ejemplo.com');
    await escribir(tester, 'Contraseña', 'equivocada');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);

    await escribir(tester, 'Contraseña', 'secreto123');
    await tester.tap(find.text('Entrar'));
    await esperar(tester, find.text('Hola, Alex'));
    expect(find.text('Desarrollador Móvil Jr.'), findsOneWidget);
  });

  testWidgets('con sesión guardada entra directo y puede cargar ejemplos', (
    tester,
  ) async {
    final entorno = await Entorno.conSesion();
    await abrir(tester, entorno);
    await esperar(tester, find.text('Hola, Alex'));
    expect(find.text('Comenzar'), findsNothing);

    await pestana(tester, 'Proyectos');
    expect(find.text('Aún no tienes proyectos'), findsOneWidget);
    await tester.tap(find.text('Cargar proyectos de ejemplo'));
    await esperar(tester, find.text('6 proyectos'));

    await pestana(tester, 'Inicio');
    // 6 demostradas + 2 en desarrollo de 10 requisitos = 70 %.
    expect(find.text('70%'), findsOneWidget);
  });

  testWidgets('CRUD: crear, editar y eliminar un proyecto', (tester) async {
    final entorno = await Entorno.conSesion();
    await abrir(tester, entorno);
    await esperar(tester, find.text('Hola, Alex'));
    await pestana(tester, 'Proyectos');

    // Crear
    await tester.tap(find.byTooltip('Agregar proyecto'));
    await tester.pumpAndSettle();
    final formulario = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Guardar proyecto'),
      300,
      scrollable: formulario,
    );
    await tester.tap(find.text('Guardar proyecto'));
    await tester.pumpAndSettle();
    expect(find.text('Revisa los campos marcados en rojo.'), findsOneWidget);
    expect(find.text('Agrega al menos una tecnología'), findsOneWidget);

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
      scrollable: formulario,
    );
    await tester.tap(find.text('Guardar proyecto'));
    await tester.pumpAndSettle();
    expect(find.text('1 proyecto'), findsOneWidget);
    expect(find.text('App con pruebas'), findsOneWidget);
    final enBase = await entorno.proyectos
        .observarProyectos(entorno.sesion.uid)
        .first;
    expect(enBase.single.tecnologias, ['flutter_test']);

    // Editar
    await tester.tap(find.text('App con pruebas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Más opciones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar proyecto'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'App con tests');
    await tester.scrollUntilVisible(
      find.text('Guardar cambios'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('App con tests'), findsOneWidget);

    // Eliminar
    await tester.tap(find.byTooltip('Más opciones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar proyecto?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes proyectos'), findsOneWidget);
    final despues = await entorno.proyectos
        .observarProyectos(entorno.sesion.uid)
        .first;
    expect(despues, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la lista busca, filtra y abre el detalle', (tester) async {
    final entorno = await _conEjemplos(tester);
    await abrir(tester, entorno);
    await esperar(tester, find.text('Hola, Alex'));
    await pestana(tester, 'Proyectos');

    expect(find.text('6 proyectos'), findsOneWidget);
    await chip(tester, 'Personales');
    expect(find.text('2 proyectos'), findsOneWidget);
    expect(find.text('Sistema de ventas'), findsNothing);

    await chip(tester, 'Todos');
    await tester.enterText(find.byType(TextField), 'mysql');
    await tester.pumpAndSettle();
    expect(find.text('1 proyecto'), findsOneWidget);

    await tester.tap(find.text('Sistema de ventas'));
    await tester.pumpAndSettle();
    expect(find.text('Proyecto universitario'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Evidencias (0)'), 200);
    expect(find.textContaining('aún no tiene evidencias'), findsOneWidget);

    await tester.tap(find.byTooltip('Regresar'));
    await tester.pumpAndSettle();
    expect(find.text('Mis proyectos'), findsOneWidget);
  });

  testWidgets('destacar un proyecto se guarda y se refleja en el filtro', (
    tester,
  ) async {
    final entorno = await _conEjemplos(tester);
    await abrir(tester, entorno);
    await esperar(tester, find.text('Hola, Alex'));
    await pestana(tester, 'Proyectos');
    await chip(tester, 'Destacados');
    expect(find.text('2 proyectos'), findsOneWidget);

    await chip(tester, 'Todos');
    await tester.tap(find.text('Página web portafolio'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Destacar en mi portafolio'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Quitar de destacados'), findsOneWidget);
    await tester.tap(find.byTooltip('Regresar'));
    await tester.pumpAndSettle();

    await chip(tester, 'Destacados');
    expect(find.text('3 proyectos'), findsOneWidget);
  });

  testWidgets('la comparación y las sugerencias muestran lo que falta', (
    tester,
  ) async {
    final entorno = await _conEjemplos(tester);
    await abrir(tester, entorno);
    await esperar(tester, find.text('70%'));
    await tester.tap(find.text('Ver comparación'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Tu preparación para'), findsOneWidget);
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
    await tester.tap(find.text('Ver guía').first);
    await tester.pumpAndSettle();
    expect(find.text('Registrar un proyecto'), findsOneWidget);
  });

  testWidgets('portafolio: arma el resumen con proyectos y habilidades', (
    tester,
  ) async {
    final entorno = await _conEjemplos(tester);
    await abrir(tester, entorno);
    await esperar(tester, find.text('Hola, Alex'));
    await tester.tap(find.byTooltip('Compartir mi portafolio'));
    await tester.pumpAndSettle();

    expect(find.text('Mi portafolio'), findsOneWidget);
    expect(find.textContaining('Portafolio de Alex Rivera'), findsOneWidget);
    expect(
      find.textContaining(
        'Objetivo: Desarrollador Móvil Jr. (preparación 70%)',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('https://github.com/ejemplo/app-tareas'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Compartir portafolio'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Compartir portafolio'), findsOneWidget);
  });

  testWidgets('si la sesión termina sola, regresa a la pantalla de acceso', (
    tester,
  ) async {
    final entorno = await Entorno.conSesion();
    await abrir(tester, entorno);
    await esperar(tester, find.text('Hola, Alex'));

    // Por ejemplo, Firebase invalida la sesión porque se borró la cuenta.
    await entorno.auth.cerrarSesion();
    await tester.pumpAndSettle();
    expect(find.text('Qué gusto verte'), findsOneWidget);
  });

  testWidgets('perfil: cambia el objetivo, edita datos y cierra sesión', (
    tester,
  ) async {
    final entorno = await Entorno.conSesion();
    await abrir(tester, entorno);
    await esperar(tester, find.text('Hola, Alex'));
    await pestana(tester, 'Perfil');
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('alex@ejemplo.com'), findsOneWidget);

    await tester.tap(find.text('Mi objetivo profesional'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ciencia de Datos'));
    await tester.pump();
    await tester.tap(find.text('Guardar objetivo'));
    await tester.pumpAndSettle();
    expect(find.text('Analista de Datos Jr.'), findsOneWidget);
    var guardado = await entorno.perfil.obtenerUsuario(entorno.sesion.uid);
    expect(guardado!.objetivoId, 'datos_jr');

    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Alex R. Pérez');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Alex R. Pérez'), findsOneWidget);
    guardado = await entorno.perfil.obtenerUsuario(entorno.sesion.uid);
    expect(guardado!.nombre, 'Alex R. Pérez');

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Qué gusto verte'), findsOneWidget);
    expect(entorno.auth.usuarioActual, isNull);
  });
}
