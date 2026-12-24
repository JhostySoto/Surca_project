import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_admin.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/admin_screen.dart';
import 'package:surca/screens/welcome_screen.dart';
import 'package:surca/widgets/admin/menu_admin.dart';
import 'package:surca/widgets/admin/metricas_admin.dart';
import 'package:surca/widgets/selector_rol.dart';

// Todos los datos son los simulados del panel.
Future<ApiAdminSimulada> _abrir(
  WidgetTester tester, {
  Size tamano = const Size(360, 804),
}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = ApiAdminSimulada(demora: Duration.zero);
  await tester.pumpWidget(MaterialApp(home: AdminScreen(api: api)));
  await tester.pumpAndSettle();
  return api;
}

Future<void> _ir(WidgetTester tester, String seccion) async {
  await tester.tap(find.text(seccion).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el resumen avisa que los datos son simulados', (tester) async {
    await _abrir(tester);
    expect(find.text('Datos simulados de ejemplo'), findsOneWidget);
    expect(find.text('Productores'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('la cuenta se abre desde el círculo de arriba y ahí se sale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 804);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/panel',
        routes: {
          '/panel': (_) =>
              AdminScreen(api: ApiAdminSimulada(demora: Duration.zero)),
          WelcomeScreen.ruta: (_) => const Scaffold(body: Text('bienvenida')),
        },
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute(
            builder: (_) =>
                AdminScreen(api: ApiAdminSimulada(demora: Duration.zero)),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsNothing);

    await tester.tap(find.byKey(const Key('perfil_admin')));
    await tester.pumpAndSettle();
    expect(find.text('Administrador de Surca'), findsOneWidget);
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('bienvenida'), findsOneWidget);
  });

  testWidgets('en pantalla ancha las secciones van a un lado', (tester) async {
    await _abrir(tester, tamano: const Size(1200, 800));
    expect(find.byType(MenuAdmin), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Administración · Resumen'), findsOneWidget);
    expect(find.text('Datos simulados de ejemplo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final tamano in const [
    Size(320, 640),
    Size(360, 804),
    Size(800, 360),
    Size(820, 1180),
    Size(1000, 600),
    Size(1536, 780),
  ]) {
    testWidgets('todas las secciones entran en $tamano', (tester) async {
      await _abrir(tester, tamano: tamano);
      expect(tester.takeException(), isNull);
      for (final icono in [
        Icons.people_outline_rounded,
        Icons.storefront_outlined,
        Icons.receipt_long_outlined,
        Icons.history_rounded,
      ]) {
        await tester.tap(find.byIcon(icono).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$icono');
      }
    });
  }

  testWidgets('la campana lleva a los pedidos por atender', (tester) async {
    await _abrir(tester, tamano: const Size(1536, 780));
    await tester.tap(find.byKey(const Key('campana_admin')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('aviso_pedidos')));
    await tester.pumpAndSettle();
    expect(find.text('Administración · Pedidos'), findsOneWidget);
    expect(find.text('Enviado'), findsNWidgets(3));
    expect(find.text('Entregado'), findsNothing);
  });

  testWidgets('la campana deja aprobar fotos y bloquear al productor', (
    tester,
  ) async {
    final api = await _abrir(tester, tamano: const Size(400, 2000));
    await tester.tap(find.byKey(const Key('campana_admin')));
    await tester.pumpAndSettle();
    expect(find.text('Fotos por revisar (2)'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('ver_foto_f1')));
    await tester.pump();
    expect(find.byType(ImageFiltered), findsOneWidget);

    await tester.tap(find.byKey(const Key('aprobar_f1')));
    await tester.pumpAndSettle();
    expect(find.text('Fotos por revisar (1)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('bloquear_f2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar_bloqueo')));
    await tester.pumpAndSettle();
    expect(find.text('No hay fotos por revisar.'), findsOneWidget);
    final cuentas = await tester.runAsync(api.usuarios);
    expect(cuentas!.firstWhere((u) => u['id'] == 'u1')['activo'], isFalse);
  });

  testWidgets('buscar en el resumen abre la sección con la búsqueda', (
    tester,
  ) async {
    await _abrir(tester);
    await tester.enterText(find.byKey(const Key('buscar_admin')), 'persona2');
    await tester.pumpAndSettle();
    expect(find.text('Usuarios (1)'), findsOneWidget);
    await tester.tap(find.text('Ver en Usuarios'));
    await tester.pumpAndSettle();
    expect(find.text('Persona simulada 2'), findsOneWidget);
    expect(find.text('Persona simulada 1'), findsNothing);
  });

  testWidgets('los usuarios se dividen por tipo', (tester) async {
    await _abrir(tester, tamano: const Size(400, 3000));
    await _ir(tester, 'Usuarios');
    for (final titulo in ['Consumidores', 'Productores', 'Repartidores']) {
      // Una vez en el recuadro y otra como título del grupo.
      expect(find.text(titulo), findsNWidgets(2));
    }
    await tester.ensureVisible(find.byKey(const Key('filtro_admin_3')));
    await tester.tap(find.byKey(const Key('filtro_admin_3')));
    await tester.pumpAndSettle();
    expect(find.text('Repartidor de Prueba'), findsOneWidget);
    expect(find.text('Persona simulada 2'), findsNothing);
  });

  testWidgets('el período cambia las cifras del resumen', (tester) async {
    await _abrir(tester, tamano: const Size(1536, 780));
    expect(find.text('19'), findsNWidgets(2)); // tarjeta y menú
    await tester.tap(find.byKey(const Key('periodo_admin')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7 días').last);
    await tester.pumpAndSettle();
    expect(find.text('13 pedidos en total'), findsOneWidget);
  });

  testWidgets('desactivar pide el motivo y queda en el registro', (
    tester,
  ) async {
    await _abrir(tester);
    await _ir(tester, 'Usuarios');
    await tester.enterText(find.byKey(const Key('buscar_admin')), 'persona2');
    await tester.pumpAndSettle();
    expect(find.text('Persona simulada 1'), findsNothing);

    await tester.tap(find.text('Desactivar'));
    await tester.pumpAndSettle();
    // Sin motivo no se puede confirmar.
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('campo_motivo')), 'Prueba');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Reactivar'), findsOneWidget);

    await _ir(tester, 'Registro');
    expect(find.text('Cuenta desactivada: Persona simulada 2'), findsOneWidget);
    expect(find.text('Motivo: Prueba'), findsOneWidget);
  });

  testWidgets('ocultar un producto lo marca y se puede mostrar otra vez', (
    tester,
  ) async {
    final api = await _abrir(tester);
    await _ir(tester, 'Productos');
    await tester.tap(find.text('Ocultar').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo_motivo')), 'Prueba');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Oculto por administración'), findsOneWidget);

    await tester.tap(find.text('Mostrar'));
    await tester.pumpAndSettle();
    expect(find.text('Oculto por administración'), findsNothing);
    expect(await tester.runAsync(api.acciones), hasLength(6));
  });

  test('sin la API el panel usa los datos simulados', () {
    expect(ApiAdmin.segunLaApp().simulada, isTrue);
  });

  testWidgets('al registrarse no se puede elegir administrador', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SelectorRol(
            valor: Rol.comprador,
            alCambiar: (_) {},
            detalle: true,
          ),
        ),
      ),
    );
    expect(find.text('Productor'), findsOneWidget);
    expect(find.text('Comprador'), findsOneWidget);
    expect(find.text('Administrador'), findsNothing);
  });

  test('las métricas se calculan con la lista de pedidos', () {
    final hoy = DateTime(2026, 12, 14, 12);
    Map<String, dynamic> pedido(
      int diasAtras,
      String estado,
      int centavos, {
      String producto = 'Papa',
      String productor = 'Finca',
    }) => {
      'producto': producto,
      'productor': productor,
      'estado': estado,
      'total_centavos': centavos,
      'creado_en': hoy.subtract(Duration(days: diasAtras)).toIso8601String(),
    };
    final m = Metricas.desde([
      pedido(0, 'entregado', 200),
      pedido(0, 'enviado', 100, producto: 'Mango'),
      pedido(3, 'entregado', 400, productor: 'Granja'),
      pedido(5, 'rechazado', 50, producto: 'Mango'),
      pedido(30, 'entregado', 600),
    ], hoy: hoy);

    expect(m.total, 5);
    expect(m.porDia, hasLength(Metricas.dias));
    expect(m.porDia.last.pedidos, 2);
    // El de hace 30 días queda fuera del gráfico.
    expect(m.porDia.fold<int>(0, (s, d) => s + d.pedidos), 4);
    expect(m.tasaEntrega, closeTo(0.6, 0.001));
    expect(m.tasaRechazo, closeTo(0.2, 0.001));
    expect(m.ticketPromedioCentavos, 400);
    expect(m.productos.first, (nombre: 'Papa', pedidos: 3));
    expect(m.productores.first, (nombre: 'Finca', centavos: 800));
  });

  testWidgets('el resumen muestra las métricas', (tester) async {
    await _abrir(tester);
    for (final clave in [
      'metrica_por_dia',
      'metrica_estados',
      'metrica_productos',
      'metrica_productores',
    ]) {
      await tester.scrollUntilVisible(
        find.byKey(Key(clave)),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(Key(clave)), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
