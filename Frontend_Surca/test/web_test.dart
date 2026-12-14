import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/widgets/fondo_gota.dart';
import 'package:surca/widgets/amplio/columna_entrar.dart';
import 'package:surca/screens/welcome_screen.dart';
import 'package:surca/widgets/ancho_maximo.dart';
import 'package:surca/widgets/catalogo/riel_catalogo.dart';

/// Ancho que recibe el contenido en una ventana del tamaño [ventana].
Future<double> anchoEn(WidgetTester tester, Size ventana) async {
  tester.view.physicalSize = ventana;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const MaterialApp(
      home: Scaffold(
        body: Centrado(ancho: 640, child: SizedBox.expand(key: Key('dentro'))),
      ),
    ),
  );
  return tester.getSize(find.byKey(const Key('dentro'))).width;
}

void main() {
  pruebasDeMenu();
  pruebasDeBienvenida();

  testWidgets('en la computadora el contenido queda en una columna', (
    tester,
  ) async {
    expect(await anchoEn(tester, const Size(1280, 760)), 640);
  });

  testWidgets('en el teléfono de pie usa todo el ancho', (tester) async {
    expect(await anchoEn(tester, const Size(360, 804)), 360);
  });

  testWidgets('en el teléfono acostado no cambia', (tester) async {
    expect(await anchoEn(tester, const Size(804, 360)), 804);
  });
}

void pruebasDeMenu() {
  Future<bool> menuAbierto(WidgetTester tester, Size ventana) async {
    tester.view.physicalSize = ventana;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              RielCatalogo(
                secciones: const [
                  (icono: Icons.home, texto: 'Uno'),
                  (icono: Icons.person, texto: 'Dos'),
                ],
                actual: 0,
                alElegir: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    return tester.widget<NavigationRail>(find.byType(NavigationRail)).extended;
  }

  testWidgets('en la computadora el menú lateral va abierto', (tester) async {
    expect(await menuAbierto(tester, const Size(1280, 760)), isTrue);
    expect(find.text('Surca'), findsOneWidget);
  });

  testWidgets('en el teléfono acostado el menú va cerrado', (tester) async {
    expect(await menuAbierto(tester, const Size(804, 360)), isFalse);
  });
}

void pruebasDeBienvenida() {
  testWidgets('en la computadora la bienvenida va en dos columnas', (
    tester,
  ) async {
    const ventana = Size(1280, 760);
    tester.view.physicalSize = ventana;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    await tester.pump();
    // La gota verde del inicio no pisa la columna crema en ningún momento.
    expect(
      tester.getRect(find.byType(FondoGota)).right,
      tester.getRect(find.byType(ColumnaEntrar)).left,
    );
    await tester.pump(const Duration(seconds: 5));

    // A la izquierda la marca; a la derecha las formas de entrar.
    final mitad = ventana.width / 2;
    for (final texto in const ['Surca', 'Del surco a tu mesa.']) {
      expect(tester.getCenter(find.text(texto)).dx, lessThan(mitad));
    }
    for (final texto in const [
      'Iniciar sesión',
      'Explorar productos',
      'Regístrate aquí',
    ]) {
      expect(tester.getCenter(find.text(texto)).dx, greaterThan(mitad));
    }
    expect(tester.takeException(), isNull);
  });

  for (final ventana in const [Size(883, 955)]) {
    testWidgets('la bienvenida va al centro en $ventana', (tester) async {
      tester.view.physicalSize = ventana;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));

      for (final texto in const [
        'Surca',
        'Del surco a tu mesa.',
        'Productores de Loja, directo contigo.',
        'Iniciar sesión',
      ]) {
        final centro = tester.getCenter(find.text(texto)).dx;
        // El botón lleva una flecha, así que su texto va un poco corrido.
        final margen = texto == 'Iniciar sesión' ? 30.0 : 2.0;
        expect(centro, closeTo(ventana.width / 2, margen), reason: texto);
      }
    });
  }
}
