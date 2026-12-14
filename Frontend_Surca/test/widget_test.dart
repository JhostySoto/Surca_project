import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/detalle_producto_screen.dart';
import 'package:surca/widgets/fondo_campo.dart';

import 'ayudas.dart';

/// Lleva la app de la bienvenida hasta el catálogo, creando una cuenta.
Future<void> abrirCatalogo(WidgetTester tester) async {
  await abrirIngreso(tester);
  await registrar(tester);
}

void main() {
  setUp(ServicioCuentas.instancia.limpiar);

  testWidgets('la bienvenida arma el logo y "Iniciar" lleva al ingreso', (
    tester,
  ) async {
    // Teléfono parado.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SurcaApp());
    // El logo empieza separado en sus 14 piezas.
    expect(find.byType(Image), findsNWidgets(14));
    await pasarEntrada(tester);
    expect(find.text('Iniciar sesión'), findsOneWidget);
    // El botón queda centrado.
    expect(
      tester.getCenter(find.byType(FilledButton)).dx,
      moreOrLessEquals(tester.getSize(find.byType(SurcaApp)).width / 2),
    );

    await tester.tap(find.text('Iniciar sesión').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campo_correo')), findsOneWidget);
    // Los íconos de la barra de estado se ven sobre el fondo crema.
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
  });

  testWidgets('acostado la bienvenida pone el logo a un lado y el botón al '
      'otro', (tester) async {
    tester.view.physicalSize = const Size(780, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    expect(tester.takeException(), isNull);
    final centro = tester.getSize(find.byType(SurcaApp)).width / 2;
    expect(tester.getCenter(find.byType(FilledButton)).dx, greaterThan(centro));
    await tester.tap(find.text('Iniciar sesión').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campo_correo')), findsOneWidget);
  });

  testWidgets('el fondo no deja de moverse y se pausa al salir', (
    tester,
  ) async {
    double fase() => tester
        .widget<FondoCampo>(find.byType(FondoCampo, skipOffstage: false))
        .vaiven
        .value;
    await tester.pumpWidget(const SurcaApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    final antes = fase();
    await tester.pump(const Duration(seconds: 1));
    expect(fase(), isNot(antes));

    // Sigue moviéndose aunque pase el tiempo.
    await tester.pump(const Duration(minutes: 1));
    final despues = fase();
    await tester.pump(const Duration(seconds: 1));
    expect(fase(), isNot(despues));

    // Fuera de la bienvenida queda en pausa.
    await tester.tap(find.text('Iniciar sesión').first);
    await tester.pumpAndSettle();
    final pausado = fase();
    await tester.pump(const Duration(seconds: 3));
    expect(fase(), pausado);

    // Al volver, continúa.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(fase(), isNot(pausado));
  });

  testWidgets('un toque adelanta la animación de entrada', (tester) async {
    await tester.pumpWidget(const SurcaApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    // La entrada ya terminó (el fondo sigue en movimiento).
    expect(find.text('Iniciar sesión').hitTestable().first, findsOneWidget);
  });

  testWidgets('un comprador llega al catálogo con imágenes', (tester) async {
    await abrirCatalogo(tester);
    expect(find.text('Fresco de Loja'), findsOneWidget);
    expect(find.text('Papa chola'), findsOneWidget);
    expect(find.text('Datos de ejemplo (simulados)'), findsNothing);
    expect(find.text('Tubérculos'), findsWidgets);
    expect(find.text('/ libra'), findsOneWidget);
  });

  testWidgets('el ingreso no lleva flecha y atrás vuelve a la bienvenida', (
    tester,
  ) async {
    await abrirIngreso(tester);
    for (final lado in ['Crear cuenta', 'Iniciar sesión']) {
      await tester.tap(find.text(lado));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsNothing);
    }
    await tester.binding.handlePopRoute();
    await pasarEntrada(tester);
    expect(find.text('Iniciar sesión').hitTestable().first, findsOneWidget);
  });

  testWidgets('el ingreso sale primero y el interruptor cambia al registro', (
    tester,
  ) async {
    await abrirIngreso(tester);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Registrarme'), findsNothing);
    await tester.enterText(
      find.byKey(const Key('campo_correo')),
      'prueba@surca.test',
    );

    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campo_nombre')), findsOneWidget);
    expect(find.text('Registrarme'), findsOneWidget);
    expect(find.text('Entrar'), findsNothing);

    // Al regresar se conserva lo que se había escrito.
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Registrarme'), findsNothing);
    expect(find.text('prueba@surca.test'), findsOneWidget);
  });

  testWidgets('con letra grande los tipos de cuenta no se parten', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await abrirIngreso(tester);
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    // Una sola línea: las dos etiquetas miden lo mismo de alto.
    expect(
      tester.getSize(find.text('Comprador')).height,
      tester.getSize(find.text('Productor')).height,
    );
    expect(tester.getSize(find.text('Comprador')).height, lessThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('el detalle recibe el producto elegido', (tester) async {
    await abrirCatalogo(tester);
    await tester.ensureVisible(find.text('Mango'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mango'));
    await tester.pumpAndSettle();

    expect(find.byType(DetalleProductoScreen), findsOneWidget);
    expect(find.text(r'$0,50 por unidad'), findsOneWidget);
    expect(find.text('Categoría: Frutas'), findsOneWidget);
    expect(find.byTooltip('Marcar como favorito'), findsOneWidget);
  });

  testWidgets('el favorito vuelve a la lista con la flecha del AppBar', (
    tester,
  ) async {
    await abrirCatalogo(tester);
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);

    // La tarjeta puede quedar debajo de la fila de productores.
    await tester.ensureVisible(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Marcar como favorito'));
    await tester.pump();
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);

    await volver(tester);
    await tester.pumpAndSettle();

    expect(find.byType(DetalleProductoScreen), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.text('Papa chola agregado a tus favoritos'), findsOneWidget);
  });

  testWidgets('el favorito vuelve a la lista con el gesto atrás del sistema', (
    tester,
  ) async {
    await abrirCatalogo(tester);

    await tester.ensureVisible(find.text('Plátano verde'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plátano verde'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Marcar como favorito'));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(DetalleProductoScreen), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    expect(find.text('Plátano verde agregado a tus favoritos'), findsOneWidget);
  });

  testWidgets('volver sin cambios no muestra mensaje ni marca favoritos', (
    tester,
  ) async {
    await abrirCatalogo(tester);

    // La tarjeta puede quedar debajo de la fila de productores.
    await tester.ensureVisible(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await volver(tester);
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);
  });

  testWidgets('quitar el favorito también se refleja en la lista', (
    tester,
  ) async {
    await abrirCatalogo(tester);

    // La tarjeta puede quedar debajo de la fila de productores.
    await tester.ensureVisible(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Marcar como favorito'));
    await tester.pump();
    await volver(tester);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    // La tarjeta puede quedar debajo de la fila de productores.
    await tester.ensureVisible(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papa chola'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
    await tester.tap(find.byTooltip('Quitar de favoritos'));
    await tester.pump();
    await volver(tester);
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_rounded), findsNothing);
    expect(find.text('Papa chola quitado de tus favoritos'), findsOneWidget);
  });

  testWidgets('un doble toque abre un solo detalle', (tester) async {
    await abrirCatalogo(tester);

    // Dos toques seguidos, sin que se dibuje ningún cuadro entre ellos
    // (como un doble toque muy rápido). Sin la protección se abrirían dos detalles.
    final tarjeta = tester.widget<InkWell>(
      find.ancestor(
        of: find.text('Papa chola'),
        matching: find.byType(InkWell),
      ),
    );
    tarjeta.onTap!();
    tarjeta.onTap!();
    await tester.pumpAndSettle();

    expect(find.byType(DetalleProductoScreen), findsOneWidget);

    // Con una sola ruta de detalle, un solo "atrás" vuelve al catálogo.
    await volver(tester);
    await tester.pumpAndSettle();
    expect(find.byType(DetalleProductoScreen), findsNothing);
    expect(find.text('Fresco de Loja'), findsOneWidget);
  });

  testWidgets('el cambio se conserva al girar el teléfono en el detalle', (
    tester,
  ) async {
    await abrirCatalogo(tester);

    // La tarjeta puede quedar debajo de la fila de productores.
    await tester.ensureVisible(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papa chola'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Marcar como favorito'));
    await tester.pump();

    // Simula girar el teléfono: la pantalla pasa de vertical a horizontal.
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Deja terminar las animaciones y avisos que siguen en marcha.
    await tester.pump(const Duration(seconds: 5));
  });
}
