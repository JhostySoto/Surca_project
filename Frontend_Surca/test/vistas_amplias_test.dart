import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/carrito.dart';
import 'package:surca/l10n/textos.dart';
import 'package:surca/screens/carrito_screen.dart';
import 'package:surca/screens/pedidos_screen.dart';
import 'package:surca/widgets/amplio/categorias_amplias.dart';
import 'package:surca/widgets/amplio/pedidos_amplios.dart';
import 'package:surca/widgets/amplio/carrito_amplio.dart';
import 'package:surca/widgets/aviso_flotante.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/editar_perfil_screen.dart';

Future<void> _abrir(WidgetTester tester, Size ventana, Widget pantalla) async {
  tester.view.physicalSize = ventana;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      home: pantalla,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('editar perfil en computadora muestra el resumen y los campos', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: EditarPerfilScreen(
          usuario: const Usuario(
            nombre: 'Rosa Simulada',
            correo: 'rosa@surca.test',
            rol: Rol.comprador,
          ),
          barra: (_) => const SizedBox(height: 60),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Datos personales'), findsOneWidget);
    expect(find.text('Perfil completo: 1 de 3 datos'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('perfil_sector')),
      'Vilcabamba',
    );
    await tester.pump();
    expect(find.text('Perfil completo: 2 de 3 datos'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Guardar cambios'), findsOneWidget);
    // El enlace va en una sola línea.
    expect(
      tester.getSize(find.text('Cómo usamos tus datos')).height,
      lessThan(40),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('el aviso flotante sale arriba y se va solo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => mostrarAvisoFlotante(context, 'Producto añadido'),
            child: const Text('Probar'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Probar'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Producto añadido')).dy, lessThan(200));

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Producto añadido'), findsNothing);
  });

  for (final ventana in const [Size(1000, 600), Size(1280, 760)]) {
    testWidgets('categorías, pedidos y carrito caben en $ventana', (
      tester,
    ) async {
      final api = ApiSimulada();
      final productos = (await tester.runAsync(api.obtenerProductos))!;

      await _abrir(
        tester,
        ventana,
        Scaffold(
          body: CategoriasAmplias(api: api, alElegir: (_) {}),
        ),
      );
      expect(find.text('Hortalizas'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.runAsync(
        () => api.crearPedido(
          producto: productos.first,
          cantidad: 2,
          claveIdempotencia: 'vista-$ventana',
        ),
      );
      await _abrir(tester, ventana, PedidosScreen(api: api));
      expect(find.byType(PedidosAmplios), findsOneWidget);
      expect(find.textContaining('Pedidos activos ('), findsOneWidget);
      await tester.tap(find.textContaining('Entregados ('));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final carrito = Carrito()..agregar(productos.first, disponibles: 5);
      addTearDown(carrito.dispose);
      await _abrir(tester, ventana, CarritoScreen(carrito: carrito, api: api));
      expect(find.byType(CarritoAmplio), findsOneWidget);
      expect(find.text('Resumen de compra'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
