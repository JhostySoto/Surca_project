import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_pedidos.dart';
import 'package:surca/data/almacen_productos.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/models/pedido.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/screens/mi_catalogo_screen.dart';

// Los datos de ejemplo de estas pruebas son inventados.
const _papa = Producto(
  id: 'uk1',
  nombre: 'Papa de prueba',
  categoria: Categoria.tuberculos,
  productor: 'Local de prueba',
  precioCentavos: 45,
  unidad: 'libra',
  descripcion: 'Producto simulado',
  imagen: '',
  cantidadDisponible: 20,
);

Pedido _pedido(String id, {int cantidad = 5}) => Pedido(
  id: id,
  producto: _papa.nombre,
  imagen: '',
  cantidad: cantidad,
  unidad: 'libra',
  precioUnitarioCentavos: 45,
  totalCentavos: 45 * cantidad,
  estado: EstadoPedido.enviado,
  creadoEn: DateTime.now().subtract(const Duration(minutes: 10)),
);

void _guardarPedido(String id, {int cantidad = 5}) {
  AlmacenPedidos.instancia.guardar((
    comprador: 'ana@prueba.ec',
    compradorNombre: 'Ana Prueba',
    productoId: _papa.id,
    claveIdempotencia: id,
    pedido: _pedido(id, cantidad: cantidad),
  ));
}

Future<ApiSimulada> _abrir(WidgetTester tester) async {
  final api = ApiSimulada(demora: Duration.zero);
  await tester.pumpWidget(MaterialApp(home: MiCatalogoScreen(api: api)));
  await tester.pumpAndSettle();
  return api;
}

void main() {
  setUp(() {
    AlmacenPedidos.instancia.limpiar();
    AlmacenProductos.instancia.limpiar();
    AlmacenProductos.instancia.guardar((
      correo: '',
      claveIdempotencia: 'k1',
      producto: _papa,
    ));
  });

  testWidgets('el catálogo muestra los productos en tarjetas', (tester) async {
    await _abrir(tester);
    expect(find.text('Mis productos'), findsOneWidget);
    expect(find.text('Papa de prueba'), findsOneWidget);
    expect(find.text('Disponibles: 20'), findsOneWidget);
  });

  testWidgets('el buscador deja solo lo que se escribe', (tester) async {
    await _abrir(tester);
    await tester.enterText(find.byKey(const Key('campo_busqueda')), 'mango');
    await tester.pumpAndSettle();
    expect(find.text('Papa de prueba'), findsNothing);
    expect(find.text('No encontramos productos'), findsOneWidget);
  });

  testWidgets('un pedido nuevo se confirma y pasa a Confirmados', (
    tester,
  ) async {
    _guardarPedido('p1');
    await _abrir(tester);
    await tester.tap(find.text('Pedidos'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Prueba'), findsOneWidget);
    expect(find.text('Nuevos (1)'), findsOneWidget);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido de Ana Prueba confirmado'), findsOneWidget);
    expect(find.text('Nuevos (0)'), findsOneWidget);
    expect(find.text('Confirmados (1)'), findsOneWidget);
    expect(
      AlmacenPedidos.instancia.de('ana@prueba.ec').single.estado,
      EstadoPedido.confirmado,
    );
  });

  testWidgets('rechazar un pedido devuelve las existencias', (tester) async {
    _guardarPedido('p1', cantidad: 8);
    final api = await _abrir(tester);
    expect(api.disponibles(_papa), 12);

    await tester.tap(find.text('Pedidos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rechazar'));
    await tester.pumpAndSettle();
    expect(api.disponibles(_papa), 20);
    expect(find.text('Nuevos (0)'), findsOneWidget);
  });

  testWidgets('las estadísticas cuentan solo los pedidos confirmados', (
    tester,
  ) async {
    _guardarPedido('p1', cantidad: 10); // $4,50
    _guardarPedido('p2'); // sin confirmar
    await _abrir(tester);
    AlmacenPedidos.instancia.cambiarEstado('p1', EstadoPedido.confirmado);

    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.textContaining('\$4,50'), findsOneWidget);
    expect(find.text('Papa de prueba'), findsOneWidget);
    expect(find.text('10 libra vendidas'), findsOneWidget);
  });

  testWidgets('el lápiz cambia el precio y lo que hay', (tester) async {
    await _abrir(tester);
    await tester.tap(find.byTooltip('Editar Papa de prueba'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('editar_nombre')),
      'Papa chola',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Precio por libra'),
      '0,60',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Disponibles'), '15');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('Papa chola se actualizó'), findsOneWidget);
    expect(find.text('Papa chola'), findsWidgets);
    expect(find.text('Disponibles: 15'), findsOneWidget);
    expect(find.textContaining('\$0,60'), findsOneWidget);
  });

  testWidgets('el menú elimina el producto después de confirmar', (
    tester,
  ) async {
    await _abrir(tester);
    await tester.tap(find.byTooltip('Más opciones de Papa de prueba'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar producto'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar Papa de prueba?'), findsOneWidget);
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Papa de prueba se eliminó'), findsOneWidget);
    expect(find.text('¡Tu catálogo está listo para crecer!'), findsOneWidget);
  });
}
