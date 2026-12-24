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

  testWidgets('el paisaje se mueve, salvo que se pida sin animaciones', (
    tester,
  ) async {
    PaisajeAcceso.animar = true;
    addTearDown(() => PaisajeAcceso.animar = false);
    Widget campo({required bool sinAnimaciones}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: sinAnimaciones),
        child: const PaisajeAcceso(),
      ),
    );
    bool seMueve() => tester.binding.hasScheduledFrame;

    await tester.pumpWidget(campo(sinAnimaciones: false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(seMueve(), isTrue);
    await tester.pumpWidget(campo(sinAnimaciones: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(seMueve(), isFalse);
  });

  testWidgets('el viento espera mientras corre la puerta y luego sigue', (
    tester,
  ) async {
    PaisajeAcceso.animar = true;
    addTearDown(() => PaisajeAcceso.animar = false);
    final puerta = AnimationController(
      vsync: tester,
      duration: const Duration(milliseconds: 400),
    );
    addTearDown(puerta.dispose);
    await tester.pumpWidget(MaterialApp(home: PaisajeAcceso(avance: puerta)));
    await tester.pump(const Duration(milliseconds: 100));
    // El viento es lo único que se mueve con la puerta quieta.
    expect(tester.binding.transientCallbackCount, 1);
    puerta.forward();
    await tester.pump(const Duration(milliseconds: 100));
    // Ahora solo se mueve la puerta.
    expect(tester.binding.transientCallbackCount, 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(puerta.isCompleted, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, 1);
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
