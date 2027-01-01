import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/control_repartidor.dart';
import 'package:surca/screens/registro_repartidor_screen.dart';
import 'package:surca/screens/repartidor_screen.dart';

void main() {
  Future<void> abrir(WidgetTester tester, Size tamano) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: RegistroRepartidorScreen()),
    );
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final destino = find.text(texto);
    await tester.ensureVisible(destino);
    await tester.tap(destino);
    await tester.pumpAndSettle();
  }

  Future<void> escribir(WidgetTester tester, Map<String, String> datos) async {
    for (final dato in datos.entries) {
      await tester.enterText(find.byKey(Key(dato.key)), dato.value);
    }
  }

  // Datos inventados solo para la prueba.
  const personales = {
    'repartidor_nombre': 'Repartidor Prueba',
    'repartidor_cedula': '1100000007',
    'repartidor_correo': 'repartidor@example.com',
    'repartidor_telefono': '0900000000',
  };

  test('el control rechaza datos mal escritos', () {
    expect(controlarCedula('1100000007'), isNull);
    expect(controlarCedula('1100000008'), isNotNull);
    expect(controlarCedula('9900000000'), isNotNull);
    expect(controlarCelular('0900000000'), isNull);
    expect(controlarCelular('1234567890'), isNotNull);
    expect(controlarNombre('Solo'), isNotNull);
    expect(controlarPlaca('LBA-1234'), isNull);
    expect(controlarPlaca('AB123C'), isNull);
    expect(controlarPlaca('12-ABC'), isNotNull);
  });

  /// Elige provincia y cantón con el buscador.
  Future<void> elegirCanton(WidgetTester tester) async {
    for (final selector in ['selector_provincia', 'selector_canton']) {
      await tester.ensureVisible(find.byKey(Key(selector)));
      await tester.tap(find.byKey(Key(selector)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('selector_buscar')), 'Loja');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Loja'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('no avanza sin datos y la bicicleta no pide placa', (
    tester,
  ) async {
    await abrir(tester, const Size(1280, 700));

    await tocar(tester, 'Continuar');
    expect(find.text('Escribe tu nombre y apellido'), findsOneWidget);
    expect(find.byKey(const Key('repartidor_sector')), findsNothing);

    await escribir(tester, personales);
    await tocar(tester, 'Continuar');
    expect(find.byKey(const Key('repartidor_placa')), findsOneWidget);

    await tocar(tester, 'Bicicleta');
    expect(find.byKey(const Key('repartidor_placa')), findsNothing);
    expect(find.text('Tengo licencia de conducir vigente'), findsNothing);
  });

  testWidgets('los tres pasos caben sin bajar y entran a su vista', (
    tester,
  ) async {
    await abrir(tester, const Size(1280, 800));
    double sobra() => tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .maxScrollExtent;

    expect(sobra(), 0);
    await escribir(tester, personales);
    await tocar(tester, 'Continuar');
    await escribir(tester, {'repartidor_placa': 'lba-1234'});
    await elegirCanton(tester);
    await tocar(tester, 'Tengo licencia de conducir vigente');
    expect(sobra(), 0);
    await tocar(tester, 'Continuar');

    // Se puede volver tocando un paso hecho, sin perder lo escrito.
    await tocar(tester, '1. Tus datos');
    expect(find.text('Repartidor Prueba'), findsOneWidget);
    await tocar(tester, 'Continuar');
    await tocar(tester, 'Continuar');

    await tocar(tester, 'Tarde');
    await tester.tap(find.byKey(const Key('repartidor_acepta')));
    await tester.tap(find.byKey(const Key('repartidor_acepta_privacidad')));
    await tester.pump();
    expect(sobra(), 0);
    await tocar(tester, 'Registrarme');

    expect(find.byType(RepartidorScreen), findsOneWidget);
    // El nombre se ve al abrir el perfil, pulsando la foto.
    final perfil = find.byTooltip('Perfil').evaluate().isNotEmpty
        ? find.byTooltip('Perfil')
        : find.byTooltip('Ver mi perfil');
    await tester.tap(perfil);
    await tester.pumpAndSettle();
    expect(find.text('Repartidor Prueba'), findsWidgets);
    expect(find.byTooltip('Volver'), findsNothing);
  });

  testWidgets('en el teléfono no se desborda', (tester) async {
    await abrir(tester, const Size(360, 700));
    expect(tester.takeException(), isNull);
    await escribir(tester, personales);
    await tocar(tester, 'Continuar');
    expect(find.byKey(const Key('repartidor_sector')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tocar(tester, 'Bicicleta');
    await elegirCanton(tester);
    await tocar(tester, 'Continuar');
    expect(find.text('18:00 – 21:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
