import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_productos.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/l10n/textos.dart';
import 'package:surca/main.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/recursos/imagenes.dart';
import 'package:surca/screens/catalogo_screen.dart';
import 'package:surca/screens/mi_catalogo_screen.dart';

Future<void> abrir(
  WidgetTester tester, {
  String idioma = 'es',
  Brightness brillo = Brightness.light,
  double letra = 1,
  Widget pantalla = const CatalogoScreen(),
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brillo),
      locale: Locale(idioma),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(letra)),
        child: child!,
      ),
      home: pantalla,
    ),
  );
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  test('el mensaje de resultados sirve para 0, 1 y varios', () {
    final es = lookupAppLocalizations(const Locale('es'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect([0, 1, 4].map(es.cantidadResultados), [
      'Sin resultados',
      '1 resultado',
      '4 resultados',
    ]);
    expect([0, 1, 4].map(en.cantidadResultados), [
      'No results',
      '1 result',
      '4 results',
    ]);
  });

  testWidgets('el logotipo cambia con el modo', (tester) async {
    Finder logo(String ruta) => find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == ruta,
    );

    await abrir(tester);
    expect(logo(Imagenes.marca), findsOneWidget);
    await abrir(tester, brillo: Brightness.dark);
    expect(logo(Imagenes.marcaOscura), findsOneWidget);
  });

  testWidgets('en inglés y con letra al 200 % no se desborda', (tester) async {
    await abrir(tester, idioma: 'en', letra: 2);

    expect(find.textContaining('results'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la app sigue el idioma del teléfono', (tester) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('Mi catálogo del productor en inglés, oscuro y al 200 %', (
    tester,
  ) async {
    // Producto simulado, solo para esta prueba.
    AlmacenProductos.instancia.limpiar();
    addTearDown(AlmacenProductos.instancia.limpiar);
    AlmacenProductos.instancia.guardar((
      correo: '',
      claveIdempotencia: 'k1',
      producto: const Producto(
        id: 'uk1',
        nombre: 'Papa de prueba',
        categoria: Categoria.tuberculos,
        productor: 'Local de prueba',
        precioCentavos: 45,
        unidad: 'libra',
        descripcion: 'Producto simulado',
        imagen: '',
        cantidadDisponible: 20,
      ),
    ));
    await abrir(
      tester,
      idioma: 'en',
      brillo: Brightness.dark,
      letra: 2,
      pantalla: MiCatalogoScreen(api: ApiSimulada(demora: Duration.zero)),
    );

    expect(find.text('My catalog'), findsOneWidget);
    expect(find.text('Publish product'), findsOneWidget);
    expect(find.text('Available: 20', skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
