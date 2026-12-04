import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/tema/tema_app.dart';

/// Ayudas para las capturas de la auditoría GTA S6 (Félix Rodas).
/// Dibujan la pantalla real como un teléfono de 412 x 915 y la guardan en PNG
/// con `flutter test ... --update-goldens`.

/// Carga Roboto y los íconos de Material desde el SDK de Flutter, para que las
/// capturas muestren letras e íconos reales y no cuadros.
Future<void> cargarFuentes() async {
  final raiz = Platform.environment['FLUTTER_ROOT'];
  if (raiz == null) return;
  final carpeta = '$raiz/bin/cache/artifacts/material_fonts';
  Future<ByteData>? leer(String nombre) {
    final archivo = File('$carpeta/$nombre');
    if (!archivo.existsSync()) return null;
    return archivo.readAsBytes().then(ByteData.sublistView);
  }

  final roboto = FontLoader('Roboto');
  for (final nombre in [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]) {
    final datos = leer(nombre);
    if (datos != null) roboto.addFont(datos);
  }
  await roboto.load();
  final iconos = leer('MaterialIcons-Regular.otf');
  if (iconos != null) {
    await (FontLoader('MaterialIcons')..addFont(iconos)).load();
  }
}

Future<void> abrirComoTelefono(
  WidgetTester tester,
  Widget pantalla, {
  double letra = 1,
  bool oscuro = false,
  double ancho = 412,
  Map<String, WidgetBuilder> rutas = const {},
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(ancho * 2, 1830);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: oscuro ? ThemeMode.dark : ThemeMode.light,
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

/// Llega al paso 2 de Publicar y deja a la vista el botón «Publicar producto».
Future<void> irAlBotonPublicar(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('campo_producto')), 'Zanahoria');
  await tocar(tester, find.byKey(const Key('categoria_hortalizas')));
  await tocar(tester, find.byKey(const Key('boton_continuar')));
  final publicar = find.byKey(const Key('boton_publicar'));
  await tester.ensureVisible(publicar);
  await tester.pumpAndSettle();
}

Future<void> guardar(String nombre) =>
    expectLater(find.byType(MaterialApp), matchesGoldenFile('capturas/$nombre'));

/// Deja que la captura muestre un desborde (la franja amarilla y negra) sin que
/// la prueba falle: sirve para la evidencia del ANTES.
/// Devuelve la función que deja todo como estaba: llamarla al final de la prueba.
VoidCallback permitirDesbordes() {
  final anterior = FlutterError.onError;
  FlutterError.onError = (detalles) {
    if (detalles.exceptionAsString().contains('overflowed')) return;
    anterior?.call(detalles);
  };
  return () => FlutterError.onError = anterior;
}
