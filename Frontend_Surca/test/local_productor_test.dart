import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_productores.dart';
import 'package:surca/data/almacen_productos.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/models/usuario.dart';

import 'ayudas.dart';

Future<void> tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ServicioCuentas.instancia.limpiar();
    AlmacenProductos.instancia.limpiar();
  });

  testWidgets('un productor nuevo debe llenar su local antes de entrar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrirIngreso(tester);
    await registrar(tester, rol: Rol.productor);
    expect(find.text('Cuéntanos de tu local'), findsOneWidget);
    expect(find.text('Mi catálogo'), findsNothing);

    // Sin el nombre ni el origen no avanza.
    await tocar(tester, find.text('Guardar y seguir'));
    expect(find.text('Escribe el nombre de tu local'), findsOneWidget);
    expect(find.text('Escribe de dónde vienen tus productos'), findsOneWidget);
    expect(ServicioCuentas.instancia.perfilProductor, isNull);

    await llenarDatosProductor(tester);
    expect(find.text('Mi catálogo'), findsOneWidget);
    final perfil = ServicioCuentas.instancia.perfilProductor!;
    expect(perfil.nombreLocal, 'Finca Prueba');
    expect(perfil.origen, 'Sector San Lucas');
  });

  testWidgets('no se puede repetir el nombre de otro local', (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrirIngreso(tester);
    await registrar(tester, rol: Rol.productor);
    await tester.enterText(
      find.byKey(const Key('local_nombre')),
      'granja el mirador',
    );
    await tester.enterText(find.byKey(const Key('local_origen')), 'Loja');
    await tocar(tester, find.text('Guardar y seguir'));
    expect(
      find.text('Ya hay un local con ese nombre. Prueba otro.'),
      findsOneWidget,
    );
    expect(find.text('Mi catálogo'), findsNothing);
  });

  testWidgets('lo que publica sale con el nombre y el origen de su local', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrirIngreso(tester);
    await registrar(tester, rol: Rol.productor);
    await llenarDatosProductor(tester, local: 'Huerto Nuevo');

    await tester.runAsync(() async {
      final api = ApiSimulada(demora: Duration.zero);
      await api.publicarProducto(
        nombre: 'Zanahoria',
        categoria: Categoria.hortalizas,
        precioCentavos: 125,
        unidad: 'libra',
        cantidad: 20,
        descripcion: '',
        imagen: '',
        claveIdempotencia: 'k1',
      );
      final catalogo = await api.obtenerProductos();
      expect(catalogo.first.productor, 'Huerto Nuevo');
    });
    final local = AlmacenProductores.instancia.porNombre('Huerto Nuevo');
    expect(local?.origen, 'Sector San Lucas');
  });
}
