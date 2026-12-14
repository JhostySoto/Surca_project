import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/nube/nube_memoria.dart';
import 'package:surca/models/producto.dart';

Producto _producto(String id) => Producto(
  id: id,
  nombre: 'Papa de prueba (simulada)',
  categoria: Categoria.tuberculos,
  productor: 'Finca de prueba',
  precioCentavos: 45,
  unidad: 'libra',
  descripcion: '',
  imagen: '',
  cantidadDisponible: 10,
);

void main() {
  late NubeMemoria nube;

  setUp(() async {
    nube = NubeMemoria();
    await nube.guardarProducto('productor1', _producto('p1'));
    await nube.guardarProducto('productor1', _producto('p2'));
  });

  test('un producto eliminado deja de verse pero sigue guardado', () async {
    await nube.eliminarProducto('productor1', 'p1');

    final visibles = [for (final e in await nube.productos()) e.producto.id];
    expect(visibles, ['p2']);
    expect(nube.eliminadosGuardados, {'p1'});
  });

  test('otro productor no puede eliminar un producto ajeno', () async {
    await nube.eliminarProducto('productor2', 'p1');

    expect((await nube.productos()).length, 2);
    expect(nube.eliminadosGuardados, isEmpty);
  });

  test('eliminar dos veces no cambia nada más', () async {
    await nube.eliminarProducto('productor1', 'p1');
    await nube.eliminarProducto('productor1', 'p1');

    expect((await nube.productos()).length, 1);
    expect(nube.eliminadosGuardados.length, 1);
  });
}
