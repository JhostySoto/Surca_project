import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/login_screen.dart';
import 'package:surca/widgets/amplio/campo_animado.dart';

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
    // La vista recorre la ilustración de un extremo al otro.
    double vista() => tester
        .widget<CampoAnimado>(find.byKey(const Key('imagen_puerta')))
        .vista;
    expect(vista(), 1);
    await tester.enterText(correo, 'prueba@correo.com');

    await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(puerta).dx, lessThan(aLaDerecha));
    expect(nombre, findsOneWidget);
    expect(correo, findsOneWidget);
    expect(vista(), -1);

    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(puerta).dx, aLaDerecha);
    expect(nombre, findsNothing);
    // Lo escrito sigue ahí.
    expect(find.text('prueba@correo.com'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el campo se mueve, salvo que se pida sin animaciones', (
    tester,
  ) async {
    CampoAnimado.animar = true;
    addTearDown(() => CampoAnimado.animar = false);
    Widget campo({required bool sinAnimaciones}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: sinAnimaciones),
        child: const CampoAnimado(vista: 0),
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
}
