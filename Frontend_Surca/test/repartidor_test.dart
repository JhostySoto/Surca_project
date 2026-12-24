import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/entrega_ejemplo.dart';
import 'package:surca/data/historial_mes.dart';
import 'package:surca/screens/cobro_entrega_screen.dart';
import 'package:surca/screens/repartidor_screen.dart';
import 'package:surca/theme/control_tema.dart';
import 'package:surca/widgets/boton_grande.dart';
import 'package:surca/widgets/repartidor/estrellas.dart';

void main() {
  testWidgets('el repartidor ve cuánto cobrar y confirma la entrega', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));

    // Entra viendo los pedidos y decide cuál toma.
    expect(find.text('Tomar pedido'), findsWidgets);
    expect(find.textContaining('Cobrar al llegar:'), findsWidgets);
    await tester.tap(find.text('Tomar pedido').first);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(find.text('Entrega en progreso'), findsOneWidget);
    expect(find.text('Granja El Mirador'), findsOneWidget);

    // En el teléfono el botón se ve sin tener que bajar.
    expect(find.text('Confirmar entrega').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Confirmar entrega'));
    await tester.pumpAndSettle();
    expect(find.text('Cobra en efectivo'), findsOneWidget);
    expect(find.text(r'$7,25'), findsOneWidget);
    // No hay nada que escribir.
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byType(BotonGrande));
    await tester.pumpAndSettle();
    expect(find.text('Entregado'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('si pagó por transferencia no se cobra al entregar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: CobroEntregaScreen(entrega: pedidosExtraEjemplo.first)),
    );
    expect(find.text('Pagado por transferencia'), findsOneWidget);
    expect(find.text('No cobres nada al cliente.'), findsOneWidget);
    expect(find.text(r'$6,00'), findsNothing);
  });

  test('el enlace de WhatsApp lleva el número de Ecuador y el mensaje', () {
    expect(
      enlaceWhatsApp('099 000 0000', 'Hola').toString(),
      'https://wa.me/593990000000?text=Hola',
    );
    expect(enlaceWhatsApp('', 'Hola').toString(), 'https://wa.me/?text=Hola');
  });

  testWidgets('el historial resume el día, busca y abre el detalle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text('12,6 km'), findsOneWidget);
    expect(find.text('Pedido #2047'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('buscar_entrega')), 'huevos');
    await tester.pump();
    expect(find.text('Pedido #2046'), findsOneWidget);
    expect(find.text('Pedido #2047'), findsNothing);

    await tester.ensureVisible(find.text('Ver detalles'));
    await tester.tap(find.text('Ver detalles'));
    await tester.pumpAndSettle();
    expect(find.text('Hora de entrega'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('solo dos consultas por minuto', () {
    var ahora = DateTime(2026, 12, 23, 10);
    final limite = LimiteConsultas(ahora: () => ahora);
    expect(limite.intentar(), isNull);
    expect(limite.intentar(), isNull);
    ahora = ahora.add(const Duration(seconds: 20));
    expect(limite.intentar(), const Duration(seconds: 40));
    ahora = ahora.add(const Duration(seconds: 40));
    expect(limite.intentar(), isNull);
  });

  testWidgets('a la tercera consulta por mes pide esperar', (tester) async {
    LimiteConsultas.historial.reiniciar();
    addTearDown(LimiteConsultas.historial.reiniciar);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    Future<void> consultar() async {
      await tester.tap(find.byKey(const Key('elegir_periodo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mes_0')));
      await tester.pumpAndSettle();
    }

    await consultar();
    expect(find.text('Datos simulados.'), findsOneWidget);
    await consultar();
    await consultar();
    expect(
      find.textContaining('Hiciste varias consultas seguidas'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 8));
    expect(tester.takeException(), isNull);
  });

  testWidgets('el teléfono cambia entre claro y oscuro', (tester) async {
    final antes = ControlTema.instancia.value;
    addTearDown(() => ControlTema.instancia.value = antes);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));
    await tester.tap(find.byKey(const Key('cambiar_tema')));
    expect(ControlTema.instancia.value, ThemeMode.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('descarta pedidos y no toma dos a la vez', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));

    expect(find.text('Tomar pedido'), findsNWidgets(3));
    await tester.tap(find.text('Rechazar').first);
    await tester.pump();
    expect(find.text('Tomar pedido'), findsNWidgets(2));

    await tester.tap(find.text('Tomar pedido').first);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('Entrega en progreso'), findsOneWidget);

    await tester.tap(find.text('Pedidos'));
    await tester.pumpAndSettle();
    final boton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Tomar pedido'),
        matching: find.bySubtype<FilledButton>(),
      ),
    );
    expect(boton.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('con su cuenta no hay flecha y la tarjeta abre el perfil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const RepartidorScreen(nombre: 'Repartidor Prueba'),
              ),
            ),
            child: const Text('entrar'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('entrar'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Volver'), findsNothing);
    // Una cuenta nueva no tiene calificaciones: cinco estrellas vacías.
    expect(find.byType(EstrellasCalificacion), findsOneWidget);
    expect(
      tester
          .widget<EstrellasCalificacion>(find.byType(EstrellasCalificacion))
          .valor,
      0,
    );

    await tester.tap(find.byTooltip('Ver mi perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Resumen de hoy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
