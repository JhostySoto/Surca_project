// Pruebas de la auditoría GTA S6 (Deyvi Masache): comprueban los hallazgos
// de diseño adaptable y de arquitectura en el detalle, el carrito, el pedido
// enviado, los pedidos y el diálogo de confirmación.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/carrito.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/models/pedido.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/screens/carrito_screen.dart';
import 'package:surca/screens/catalogo_screen.dart';
import 'package:surca/screens/detalle_producto_screen.dart';
import 'package:surca/screens/pedido_enviado_screen.dart';
import 'package:surca/screens/pedidos_screen.dart';
import 'package:surca/tema/tema_app.dart';

void main() {
  final papa = productosEjemplo.first;

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    Size tamano = const Size(360, 800),
    double letra = 1,
    ThemeData? tema,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = tamano;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: tema ?? temaClaro,
        builder: (context, hijo) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(letra)),
          child: hijo!,
        ),
        home: pantalla,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// true si el texto necesita más ancho del que le dieron (se parte o se corta).
  bool noCabe(WidgetTester tester, Finder texto) {
    final parrafo = tester.renderObject<RenderParagraph>(texto);
    final necesita = parrafo.getMaxIntrinsicWidth(double.infinity);
    return necesita > parrafo.size.width + 0.5;
  }

  group('Eje 2: la cantidad se lee entera con la letra al 200 %', () {
    testWidgets('detalle con 12 unidades', (tester) async {
      await abrir(
        tester,
        DetalleProductoScreen(producto: papa, api: ApiSimulada()),
        letra: 2,
      );
      final mas = find.byTooltip('Agregar una unidad');
      await tester.ensureVisible(mas);
      for (var i = 0; i < 11; i++) {
        await tester.tap(mas);
        await tester.pump();
      }
      expect(find.text('12'), findsOneWidget);
      expect(noCabe(tester, find.byKey(const Key('cantidad'))), isFalse);
    });

    testWidgets('carrito con 12 unidades', (tester) async {
      final carrito = Carrito();
      addTearDown(carrito.dispose);
      for (var i = 0; i < 12; i++) {
        carrito.agregar(papa, disponibles: papa.cantidadDisponible);
      }
      await abrir(
        tester,
        CarritoScreen(carrito: carrito, api: ApiSimulada()),
        letra: 2,
      );
      expect(noCabe(tester, find.text('12')), isFalse);
    });
  });

  group('Eje 2: sin desbordes acostado y con letra al 200 %', () {
    final pedidos = [
      Pedido(
        id: 'a1',
        producto: 'Papa chola',
        imagen: '',
        cantidad: 5,
        unidad: 'libra',
        precioUnitarioCentavos: 45,
        totalCentavos: 225,
        estado: EstadoPedido.enviado,
        creadoEn: DateTime(2026, 12, 4),
      ),
    ];
    for (final (nombre, tamano, letra) in [
      ('acostado', const Size(800, 360), 1.0),
      ('acostado con letra al 200 %', const Size(800, 360), 2.0),
      ('vertical con letra al 200 %', const Size(360, 800), 2.0),
      ('tableta', const Size(1280, 800), 1.0),
    ]) {
      testWidgets('pedido enviado: $nombre', (tester) async {
        await abrir(
          tester,
          PedidoEnviadoScreen(pedidos: pedidos),
          tamano: tamano,
          letra: letra,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('mis pedidos: $nombre', (tester) async {
        await abrir(
          tester,
          PedidosScreen(api: ApiSimulada(demora: Duration.zero)),
          tamano: tamano,
          letra: letra,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Eje 4: el retroceso sale del detalle', () {
    testWidgets('el gesto atrás del sistema cierra el detalle y devuelve el '
        'producto', (tester) async {
      Object? devuelto = 'nada';
      await abrir(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                devuelto = await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DetalleProductoScreen(
                      producto: papa,
                      api: ApiSimulada(),
                    ),
                  ),
                );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.byType(DetalleProductoScreen), findsOneWidget);

      // Igual que el gesto o el botón atrás de Android.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DetalleProductoScreen), findsNothing);
      expect(devuelto, isA<Producto>());
    });
  });

  group('Eje 1: contraste de la etiqueta del estado del pedido', () {
    double luminancia(Color c) => c.computeLuminance();
    double contraste(Color a, Color b) {
      final (claro, oscuro) = luminancia(a) > luminancia(b) ? (a, b) : (b, a);
      return (luminancia(claro) + 0.05) / (luminancia(oscuro) + 0.05);
    }

    for (final (nombre, tema) in [
      ('claro', temaClaro),
      ('oscuro', temaOscuro),
    ]) {
      test('rechazado y enviado se leen en $nombre', () {
        final c = tema.colorScheme;
        // Así pinta la tarjeta: fondo surfaceContainerLow y, encima, el
        // Chip con su color semitransparente. El texto del Chip en Material 3
        // usa onSurfaceVariant.
        final rechazado = Color.alphaBlend(
          c.secondary.withValues(alpha: 0.15),
          c.surfaceContainerLow,
        );
        final enviado = Color.alphaBlend(
          c.primaryContainer.withValues(alpha: 0.6),
          c.surfaceContainerLow,
        );
        final texto = c.onSurfaceVariant;
        // ignore: avoid_print
        print(
          '$nombre: rechazado ${contraste(texto, rechazado).toStringAsFixed(2)}'
          ' · enviado ${contraste(texto, enviado).toStringAsFixed(2)}',
        );
        expect(contraste(texto, rechazado), greaterThanOrEqualTo(4.5));
        expect(contraste(texto, enviado), greaterThanOrEqualTo(4.5));
      });
    }
  });

  group('Eje 3: el detalle usa la API que le pasan', () {
    testWidgets('con la API en modo error, el pedido no se envía', (
      tester,
    ) async {
      final api = ApiSimulada(demora: Duration.zero, modo: ModoSimulado.error);
      await abrir(tester, DetalleProductoScreen(producto: papa, api: api));
      await tester.tap(find.text('Hacer pedido'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar compra'));
      await tester.pumpAndSettle();
      expect(find.byType(PedidoEnviadoScreen), findsNothing);
      expect(find.textContaining('No pudimos conectarnos'), findsOneWidget);
    });

    testWidgets('el catálogo le pasa al detalle su misma API', (tester) async {
      final api = ApiSimulada(demora: Duration.zero);
      await abrir(tester, CatalogoScreen(api: api));
      await tester.tap(find.text(papa.nombre).first);
      await tester.pumpAndSettle();
      final detalle = tester.widget<DetalleProductoScreen>(
        find.byType(DetalleProductoScreen),
      );
      expect(identical(detalle.api, api), isTrue);
    });
  });
}
