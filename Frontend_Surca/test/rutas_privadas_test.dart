import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/mi_catalogo_screen.dart';
import 'package:surca/screens/welcome_screen.dart';

Future<void> abrir(WidgetTester tester, String ruta) async {
  await tester.pumpWidget(const SurcaApp());
  await tester.pump(const Duration(seconds: 5));
  tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(ruta);
  await tester.pump();
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  setUp(ServicioCuentas.instancia.limpiar);

  testWidgets('sin sesión no se entra a Mi catálogo', (tester) async {
    await abrir(tester, MiCatalogoScreen.ruta);
    expect(find.byType(MiCatalogoScreen), findsNothing);
    expect(find.byType(WelcomeScreen), findsWidgets);
  });

  testWidgets('un comprador no entra a Mi catálogo', (tester) async {
    await tester.runAsync(
      () => ServicioCuentas.instancia.iniciarSesion(
        'comprador@surca.test',
        'SurcaComprador1',
      ),
    );
    await abrir(tester, MiCatalogoScreen.ruta);
    expect(find.byType(MiCatalogoScreen), findsNothing);
  });

  testWidgets('el productor sí entra a Mi catálogo', (tester) async {
    await tester.runAsync(
      () => ServicioCuentas.instancia.iniciarSesion(
        'productor@surca.test',
        'SurcaProductor1',
      ),
    );
    await abrir(tester, MiCatalogoScreen.ruta);
    expect(find.byType(MiCatalogoScreen), findsOneWidget);
  });
}
