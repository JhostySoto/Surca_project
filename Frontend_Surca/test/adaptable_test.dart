import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/screens/catalogo_screen.dart';
import 'package:surca/tema/tema_app.dart';

void main() {
  Future<void> abrir(WidgetTester tester, Size tamano, double letra) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = tamano;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaClaro,
        builder: (context, hijo) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(letra)),
          child: hijo!,
        ),
        home: const CatalogoScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (nombre, tamano, letra, teclado) in [
    ('vertical con letra grande', const Size(360, 800), 2.0, 0.0),
    ('horizontal', const Size(800, 360), 1.0, 0.0),
    ('horizontal con teclado', const Size(800, 360), 1.0, 200.0),
    ('horizontal con letra grande', const Size(800, 360), 2.0, 0.0),
    ('tableta', const Size(1280, 800), 1.0, 0.0),
  ]) {
    testWidgets('el catálogo no se desborda: $nombre', (tester) async {
      tester.view.viewInsets = FakeViewPadding(bottom: teclado);
      await abrir(tester, tamano, letra);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('desde 600 usa riel y no pierde lo escrito', (tester) async {
    await abrir(tester, const Size(360, 800), 1);
    expect(find.byType(NavigationRail), findsNothing);
    await tester.enterText(find.byKey(const Key('campo_busqueda')), 'papa');
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(800, 700);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('papa'), findsOneWidget);
    expect(find.text('Papa chola'), findsOneWidget);
  });
}
