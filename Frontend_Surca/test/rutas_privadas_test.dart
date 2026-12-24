import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/cuentas_prueba.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/mi_catalogo_screen.dart';
import 'package:surca/screens/repartidor_screen.dart';
import 'package:surca/screens/verificar_correo_screen.dart';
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

  testWidgets('sin sesión no se entra a la vista del repartidor', (
    tester,
  ) async {
    await abrir(tester, RepartidorScreen.ruta);
    expect(find.byType(RepartidorScreen), findsNothing);
    expect(find.byType(WelcomeScreen), findsWidgets);
  });

  testWidgets('un comprador no entra a la vista del repartidor', (
    tester,
  ) async {
    await tester.runAsync(
      () => ServicioCuentas.instancia.iniciarSesion(
        'comprador@surca.test',
        'SurcaComprador1',
      ),
    );
    await abrir(tester, RepartidorScreen.ruta);
    expect(find.byType(RepartidorScreen), findsNothing);
  });

  testWidgets('sin sesión no se entra a verificar el correo', (tester) async {
    await abrir(tester, VerificarCorreoScreen.ruta);
    expect(find.byType(VerificarCorreoScreen), findsNothing);
  });

  testWidgets('una dirección que no existe lleva a la bienvenida', (
    tester,
  ) async {
    await abrir(tester, '/no-existe');
    expect(find.byType(WelcomeScreen), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el repartidor sí entra a su vista', (tester) async {
    final cuenta = cuentasPrueba.firstWhere(
      (c) => c.usuario.rol == Rol.repartidor,
    );
    await tester.runAsync(
      () => ServicioCuentas.instancia.iniciarSesion(
        cuenta.usuario.correo,
        cuenta.contrasena,
      ),
    );
    await abrir(tester, RepartidorScreen.ruta);
    expect(find.byType(RepartidorScreen), findsOneWidget);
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
