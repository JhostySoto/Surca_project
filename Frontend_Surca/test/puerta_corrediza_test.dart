import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/login_screen.dart';
import 'package:surca/widgets/amplio/fondo_enredaderas.dart';
import 'package:surca/widgets/amplio/paisaje_acceso.dart';

void main() {
  testWidgets('la puerta se corre a crear cuenta y regresa', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 5));
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(LoginScreen.ruta);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));

    final puerta = find.byKey(const Key('puerta'));
    final correo = find.byKey(const Key('campo_correo'));
    final nombre = find.byKey(const Key('campo_nombre'));
    final aLaDerecha = tester.getTopLeft(puerta).dx;
    expect(nombre, findsNothing);
    expect(find.byType(PaisajeAcceso), findsOneWidget);
    await tester.enterText(correo, 'prueba@correo.com');

    await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(puerta).dx, lessThan(aLaDerecha));
    expect(nombre, findsOneWidget);
    expect(correo, findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(puerta).dx, aLaDerecha);
    expect(nombre, findsNothing);
    // Lo escrito sigue ahí.
    expect(find.text('prueba@correo.com'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el cuadro verde de la puerta se queda quieto', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PaisajeAcceso()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('las enredaderas brotan y vuelven a brotar', (tester) async {
    PaisajeAcceso.animar = true;
    addTearDown(() => PaisajeAcceso.animar = false);
    Widget fondo(int brote) => MaterialApp(
      home: FondoEnredaderas(
        oscuro: false,
        color: const Color(0xFFFAF6EC),
        brote: brote,
      ),
    );

    await tester.pumpWidget(fondo(0));
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();

    await tester.pumpWidget(fondo(1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
