import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:surca/data/almacen_productos.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/screens/publicar_producto_screen.dart';

import 'ayudas.dart';

Future<void> tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

final continuar = find.byKey(const Key('boton_continuar'));
final publicar = find.byKey(const Key('boton_publicar'));

Future<void> llenar(
  WidgetTester tester, {
  String precio = '1,25',
  String cantidad = '20',
}) async {
  await tester.enterText(find.byKey(const Key('campo_producto')), 'Zanahoria');
  await tocar(tester, find.byKey(const Key('categoria_hortalizas')));
  await tocar(tester, continuar);
  await tester.enterText(find.byKey(const Key('campo_precio')), precio);
  await tester.enterText(find.byKey(const Key('campo_cantidad')), cantidad);
}

Future<void> abrirFormulario(WidgetTester tester, [ApiSimulada? api]) =>
    tester.pumpWidget(MaterialApp(home: PublicarProductoScreen(api: api)));

void main() {
  setUp(() {
    ServicioCuentas.instancia.limpiar();
    AlmacenProductos.instancia.limpiar();
  });

  testWidgets('lo publicado sale en Mi catálogo y en el del comprador', (
    tester,
  ) async {
    await abrirIngreso(tester);
    await registrar(tester, rol: Rol.productor);
    await llenarDatosProductor(tester);
    expect(find.textContaining('¡Hola de nuevo,'), findsOneWidget);
    expect(find.textContaining('Finca Prueba'), findsOneWidget);
    expect(find.textContaining('Aún no publicas productos'), findsOneWidget);

    await tocar(tester, find.text('Publicar producto'));
    await llenar(tester);
    await tocar(tester, publicar);

    expect(find.text('Mi catálogo'), findsOneWidget);
    expect(find.text('Zanahoria'), findsOneWidget);
    expect(find.text(r'$1,25 por libra'), findsOneWidget);
    expect(find.text('Disponibles: 20'), findsOneWidget);

    await tester.runAsync(() async {
      final catalogo = await ApiSimulada(demora: Duration.zero)
          .obtenerProductos();
      expect(catalogo.first.nombre, 'Zanahoria');
      expect(catalogo.first.productor, 'Finca Prueba');
    });
  });

  testWidgets('con campos vacíos los marca y no guarda nada', (tester) async {
    await abrirFormulario(tester);
    await tocar(tester, continuar);
    expect(find.text('Escribe el nombre del producto'), findsOneWidget);
    expect(find.text('Elige una categoría'), findsOneWidget);
    expect(find.text('Paso 1 de 2'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('campo_producto')), 'Haba');
    await tocar(tester, find.byKey(const Key('categoria_legumbres')));
    await tocar(tester, continuar);
    await tocar(tester, publicar);
    expect(find.text('Precio mayor que 0'), findsOneWidget);
    expect(AlmacenProductos.instancia.todos(), isEmpty);
  });

  testWidgets('volver desde el paso 2 conserva lo escrito', (tester) async {
    await abrirFormulario(tester);
    await llenar(tester);
    await tocar(tester, find.byKey(const Key('unidad_cubeta')));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Paso 1 de 2'), findsOneWidget);
    expect(find.text('Zanahoria'), findsOneWidget);
    await tocar(tester, continuar);
    expect(find.text('1,25'), findsOneWidget);
    await tocar(tester, publicar);
    expect(AlmacenProductos.instancia.todos().single.unidad, 'cubeta');
  });

  testWidgets('rechaza precio cero y acepta cantidad cero', (tester) async {
    await abrirFormulario(tester);
    await llenar(tester, precio: '0', cantidad: '0');
    await tocar(tester, publicar);
    expect(find.text('Precio mayor que 0'), findsOneWidget);
    expect(AlmacenProductos.instancia.todos(), isEmpty);

    await tester.enterText(find.byKey(const Key('campo_precio')), '0,50');
    // Primero se acomoda la pantalla alrededor del campo.
    await tester.pumpAndSettle();
    await tocar(tester, publicar);
    expect(AlmacenProductos.instancia.todos().single.cantidadDisponible, 0);
  });

  testWidgets('sin conexión conserva lo escrito y luego guarda uno solo', (
    tester,
  ) async {
    final api = ApiSimulada(modo: ModoSimulado.error);
    await abrirFormulario(tester, api);
    await llenar(tester);
    await tocar(tester, publicar);
    expect(find.textContaining('No pudimos conectarnos'), findsOneWidget);
    expect(find.text('1,25'), findsOneWidget);
    expect(find.text('Zanahoria', skipOffstage: false), findsOneWidget);
    expect(AlmacenProductos.instancia.todos(), isEmpty);

    api.modo = ModoSimulado.datos;
    await tocar(tester, publicar);
    expect(AlmacenProductos.instancia.todos().length, 1);
  });

  testWidgets('la misma clave no publica dos veces', (tester) async {
    final api = ApiSimulada(demora: Duration.zero);
    Future<Producto> enviar() => api.publicarProducto(
      nombre: 'Haba',
      categoria: Categoria.otros,
      precioCentavos: 60,
      unidad: 'libra',
      cantidad: 5,
      descripcion: '',
      imagen: '',
      claveIdempotencia: 'x',
    );
    await tester.runAsync(() async {
      await enviar();
      await enviar();
    });
    expect(AlmacenProductos.instancia.todos().length, 1);
  });

  // Una imagen de un solo punto, para no depender de la cámara.
  final puntito = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwAD'
    'hgGAWjR9awAAAABJRU5ErkJggg==',
  );

  testWidgets('una foto propia se puede subir, quitar y publicar', (
    tester,
  ) async {
    final pedidos = <ImageSource>[];
    await tester.pumpWidget(
      MaterialApp(
        home: PublicarProductoScreen(
          elegirFoto: (origen) async {
            pedidos.add(origen);
            return puntito;
          },
        ),
      ),
    );
    await tocar(tester, find.byKey(const Key('tomar_foto')));
    await tocar(tester, find.text('Subir desde mis fotos'));
    expect(pedidos, [ImageSource.gallery]);
    expect(find.byKey(const Key('foto_propia')), findsOneWidget);

    await tocar(tester, find.byTooltip('Quitar tu foto'));
    expect(find.byKey(const Key('foto_propia')), findsNothing);

    await tocar(tester, find.byKey(const Key('tomar_foto')));
    await tocar(tester, find.text('Tomar una foto'));
    expect(pedidos.last, ImageSource.camera);

    await llenar(tester);
    await tester.pumpAndSettle();
    await tocar(tester, publicar);
    final guardado = AlmacenProductos.instancia.todos().single;
    expect(guardado.imagen, startsWith('data:image/jpeg;base64,'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('la foto propia se abre en grande y se puede eliminar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PublicarProductoScreen(elegirFoto: (_) async => puntito),
      ),
    );
    await tocar(tester, find.byKey(const Key('tomar_foto')));
    await tocar(tester, find.text('Tomar una foto'));
    await tocar(tester, find.byKey(const Key('foto_propia')));
    expect(find.text('Usar esta foto'), findsOneWidget);

    await tocar(tester, find.byKey(const Key('eliminar_foto')));
    expect(find.byKey(const Key('foto_propia')), findsNothing);
    expect(find.text('Usar esta foto'), findsNothing);
  });

  testWidgets('si la cámara falla se avisa y se puede seguir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PublicarProductoScreen(
          elegirFoto: (_) async =>
              throw PlatformException(code: 'camera_access_denied'),
        ),
      ),
    );
    await tocar(tester, find.byKey(const Key('tomar_foto')));
    await tocar(tester, find.text('Tomar una foto'));
    expect(find.textContaining('No pudimos abrir la cámara'), findsOneWidget);
    expect(find.byKey(const Key('foto_propia')), findsNothing);
  });

  test('lee precios con coma o punto y rechaza negativos', () {
    expect(precioEnCentavos('1,5'), 150);
    expect(precioEnCentavos('0.05'), 5);
    expect(precioEnCentavos('-2'), isNull);
    expect(precioEnCentavos('abc'), isNull);
  });
}
