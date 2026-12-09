import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/screens/demanda_screen.dart';
import 'package:surca/screens/mi_catalogo_screen.dart';
import 'package:surca/screens/publicar_producto_screen.dart';
import 'package:surca/tema/tema_app.dart';

import 'capturas_ayuda.dart' show cargarFuentes;

/// Pruebas de la auditoría GTA S6 de Félix Rodas: comprueban los hallazgos
/// de la IA en sus pantallas (productor, predicción y publicar).

Future<void> abrir(
  WidgetTester tester,
  Widget pantalla, {
  double letra = 1,
  Size tamano = const Size(360, 800),
  Map<String, WidgetBuilder> rutas = const {},
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = tamano;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: temaClaro,
      routes: rutas,
      builder: (context, hijo) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(letra)),
        child: hijo!,
      ),
      home: pantalla,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

/// El párrafo cabe entero: su alto natural no pasa del alto que recibió.
void expectSinCortar(WidgetTester tester, Finder dentroDe) {
  final parrafo = tester.renderObject<RenderParagraph>(
    find.descendant(of: dentroDe, matching: find.byType(RichText)).first,
  );
  final natural = parrafo.getMaxIntrinsicHeight(parrafo.size.width);
  expect(
    natural,
    lessThanOrEqualTo(parrafo.size.height + 0.5),
    reason: 'el texto necesita $natural px y solo tiene ${parrafo.size.height}',
  );
}

void main() {
  // Con la letra real (Roboto) las medidas son las del teléfono; la letra de
  // cuadros que usan las pruebas por defecto es más ancha.
  setUpAll(cargarFuentes);

  // IA-1 (fix): el botón «Publicar producto» no corta su texto con letra al 200 %.
  testWidgets('con letra al 200 % el botón de publicar se lee entero', (
    tester,
  ) async {
    await abrir(
      tester,
      PublicarProductoScreen(api: ApiSimulada(demora: Duration.zero)),
      letra: 2,
    );
    await tester.enterText(
      find.byKey(const Key('campo_producto')),
      'Zanahoria',
    );
    await tocar(tester, find.byKey(const Key('categoria_hortalizas')));
    await tocar(tester, find.byKey(const Key('boton_continuar')));

    final publicar = find.byKey(const Key('boton_publicar'));
    await tester.ensureVisible(publicar);
    await tester.pumpAndSettle();
    expect(publicar, findsOneWidget);
    expectSinCortar(tester, publicar);
    expect(tester.takeException(), isNull);
  });

  // IA-2 (fix): Predicción recibe la misma API que Mi catálogo.
  testWidgets('Mi catálogo le pasa su API a Predicción', (tester) async {
    final api = ApiSimulada(demora: Duration.zero);
    await abrir(
      tester,
      MiCatalogoScreen(api: api),
      rutas: {DemandaScreen.ruta: DemandaScreen.desdeRuta},
    );
    await tocar(tester, find.text('Estadísticas'));
    await tocar(tester, find.text('Predicción de demanda'));

    final prediccion = tester.widget<DemandaScreen>(find.byType(DemandaScreen));
    expect(prediccion.api, same(api));
  });

  testWidgets('el modo de prueba elegido en Mi catálogo llega a Predicción', (
    tester,
  ) async {
    final api = ApiSimulada(demora: Duration.zero);
    await abrir(
      tester,
      MiCatalogoScreen(api: api),
      rutas: {DemandaScreen.ruta: DemandaScreen.desdeRuta},
    );
    // Sin conexión Estadísticas ya no muestra el acceso, así que el error se
    // elige después de llegar a la tarjeta.
    await tocar(tester, find.text('Estadísticas'));
    api.modo = ModoSimulado.error;
    await tocar(tester, find.text('Predicción de demanda'));

    // Con la misma API, Predicción también muestra el error de conexión.
    expect(find.textContaining('No pudimos conectarnos'), findsOneWidget);
  });

  // Hallazgo de la verificación: la tarjeta de la semana se desbordaba.
  testWidgets('con letra al 200 % la tarjeta de la semana no se desborda', (
    tester,
  ) async {
    await abrir(
      tester,
      DemandaScreen(api: ApiSimulada(demora: Duration.zero)),
      letra: 2,
      tamano: const Size(412, 915),
    );
    await tester.scrollUntilVisible(
      find.textContaining('Semana del'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Semana normal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // IA-3 (falso positivo): los números de la gráfica no se parten.
  testWidgets('con letra al 200 % los números de la gráfica no se parten', (
    tester,
  ) async {
    await abrir(
      tester,
      DemandaScreen(api: ApiSimulada(demora: Duration.zero)),
      letra: 2,
    );
    await tester.scrollUntilVisible(
      find.text('Antes y lo que viene'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    for (final numero in ['36', '40', '38', '42', '41', '48']) {
      for (final elemento in find.text(numero).evaluate()) {
        final parrafo = tester.renderObject<RenderParagraph>(
          find
              .descendant(
                of: find.byWidget(elemento.widget),
                matching: find.byType(RichText),
              )
              .first,
        );
        expect(
          parrafo.size.width,
          greaterThanOrEqualTo(
            parrafo.getMaxIntrinsicWidth(double.infinity) - 0.5,
          ),
          reason: 'el $numero debe verse en una sola línea',
        );
      }
    }
    expect(tester.takeException(), isNull);
  });
}
