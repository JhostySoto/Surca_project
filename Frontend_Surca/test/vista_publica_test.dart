import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/catalogo_screen.dart';
import 'package:surca/screens/login_screen.dart';
import 'package:surca/screens/registro_repartidor_screen.dart';
import 'package:surca/theme/control_tema.dart';
import 'package:surca/widgets/formulario_registro.dart';
import 'package:surca/widgets/fundido_tema.dart';

/// Deja terminar una transición o la entrada de la bienvenida.
Future<void> esperar(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
}

void main() {
  setUp(ServicioCuentas.instancia.limpiar);

  testWidgets('el catálogo no lleva flecha a la bienvenida', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 5));

    // El catálogo es el inicio: no hay flecha, ni sin cuenta.
    await tester.tap(find.text('Explorar productos'));
    await esperar(tester);
    expect(find.byType(CatalogoScreen), findsOneWidget);
    expect(find.byTooltip('Volver'), findsNothing);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await esperar(tester);

    // Con cuenta tampoco.
    await tester.runAsync(
      () => ServicioCuentas.instancia.iniciarSesion(
        'comprador@surca.test',
        'SurcaComprador1',
      ),
    );
    await tester.tap(find.text('Iniciar sesión'));
    await esperar(tester);
    expect(find.byType(CatalogoScreen), findsOneWidget);
    expect(find.byTooltip('Volver'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el botón de la cuenta despliega el perfil ahí mismo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(
      () => ServicioCuentas.instancia.iniciarSesion(
        'comprador@surca.test',
        'SurcaComprador1',
      ),
    );
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 5));
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(CatalogoScreen.ruta);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Cerrar sesión'), findsNothing);
    expect(find.byTooltip('Switch to English'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.expand_more_rounded));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    for (final texto in const ['Historial de Pedidos', 'Cerrar sesión']) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
    expect(find.text('Mis Productos Favoritos'), findsNothing);
    expect(find.text('Configuración'), findsNothing);
    expect(find.byTooltip('Editar perfil'), findsOneWidget);
    expect(find.text('Mango'), findsWidgets);

    // Tocar fuera lo recoge de a poco y al final desaparece.
    await tester.tapAt(const Offset(5, 200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Cerrar sesión'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Cerrar sesión'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el repartidor también se abre desde el ingreso', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 5));
    final enlace = find.text('Regístrate como repartidor');

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(LoginScreen.ruta);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    // La gota del ingreso termina un cuadro después.
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(enlace);
    await tester.pump();
    await tester.tap(enlace);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(RegistroRepartidorScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el cambio a modo oscuro se desvanece y no estorba', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => ControlTema.instancia.value = ThemeMode.light);
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Explorar productos'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    // La gota del catálogo arranca un cuadro después; aquí ya termina.
    await tester.pump(const Duration(seconds: 1));

    final foto = find.descendant(
      of: find.byType(FundidoTema),
      matching: find.byWidgetPredicate(
        (w) => w is RawImage && w.fit == BoxFit.fill,
      ),
    );
    // El cambio de tema ya no está en la cabecera: se cambia desde el
    // control, como lo hace la opción del perfil.
    ControlTema.instancia.value = ThemeMode.dark;
    await tester.pump();
    expect(foto, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(foto, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin cuenta se mira el catálogo y comprar lleva al registro', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Explorar productos'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    // La gota del catálogo arranca un cuadro después; aquí ya termina.
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CatalogoScreen), findsOneWidget);
    expect(find.text('Mango'), findsWidgets);
    expect(find.text('Ingresar'), findsOneWidget);

    for (final accion in [
      find.byIcon(Icons.add_rounded).first,
      find.text('Pedidos'),
    ]) {
      await tester.tap(accion);
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(FormularioRegistro), findsOneWidget);
      // El visitante sí puede regresar a lo que miraba.
      expect(find.byType(BackButton), findsOneWidget);

      // La flecha del ingreso regresa a seguir mirando.
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LoginScreen), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });
}
