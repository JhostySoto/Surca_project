import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/servicio_cuentas.dart';

import 'ayudas.dart';

Future<void> tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

Future<void> entrar(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await abrirIngreso(tester);
  await registrar(tester);
}

void main() {
  setUp(ServicioCuentas.instancia.limpiar);

  testWidgets('el catálogo saluda con el nombre de la persona', (tester) async {
    await entrar(tester);
    expect(find.textContaining('Bienvenido,'), findsOneWidget);
    expect(find.text('Fresco de Loja'), findsOneWidget);
  });

  testWidgets('el carrito vacío lleva de vuelta al catálogo', (tester) async {
    await entrar(tester);
    await tocar(tester, find.byTooltip('Mi carrito'));
    expect(find.text('Carrito vacío'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('ir_al_catalogo')));
    expect(find.textContaining('Bienvenido,'), findsOneWidget);
  });

  testWidgets('tocar un productor abre su perfil con origen y productos', (
    tester,
  ) async {
    await entrar(tester);
    expect(find.text('Productores'), findsOneWidget);

    await tocar(tester, find.text('Granja El Mirador').first);
    expect(find.text('Productor'), findsOneWidget); // título de la pantalla
    expect(find.text('Datos de ejemplo (simulados)'), findsOneWidget);
    // En el teléfono los datos del local se abren con un botón.
    expect(find.textContaining('Parroquia Vilcabamba, Loja'), findsNothing);
    await tocar(tester, find.byKey(const Key('ver_local')));
    expect(find.textContaining('Parroquia Vilcabamba, Loja'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    // Los productos van debajo de los datos del local.
    await tester.scrollUntilVisible(
      find.text('Queso fresco'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Queso fresco'), findsOneWidget);
    expect(find.text('Huevos de campo'), findsOneWidget);
    expect(find.text('Papa chola'), findsNothing);

    // La flecha vuelve al catálogo completo.
    await volver(tester);
    await tester.pumpAndSettle();
    expect(find.text('Papa chola'), findsOneWidget);
  });
}
