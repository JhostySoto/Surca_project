import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_pedidos.dart';
import 'package:surca/data/compartir/compartidor.dart';
import 'package:surca/data/productos_ejemplo.dart';
import 'package:surca/data/servicio_cuentas.dart';

import 'package:surca/widgets/pestana_perfil.dart';

import 'ayudas.dart';

Future<void> entrar(WidgetTester tester) async {
  // Medidas del teléfono de pruebas.
  tester.view.physicalSize = const Size(360, 804);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await abrirIngreso(tester);
  await registrar(tester);
}

Future<void> tocar(WidgetTester tester, Finder donde) async {
  // En las pruebas la letra es más ancha: puede haber que desplazar.
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

class _CompartidorFalso extends Compartidor {
  final enlaces = <Uri>[];
  String? menu;

  @override
  bool get puedeAbrir => true;

  @override
  bool get hayMenu => true;

  @override
  void abrir(Uri enlace) => enlaces.add(enlace);

  @override
  Future<bool> abrirMenu(String texto) async {
    menu = texto;
    return true;
  }
}

Future<void> verMasCategorias(WidgetTester tester) async {
  final boton = find.byKey(const Key('mas_categorias'));
  await tester.scrollUntilVisible(
    boton,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.ensureVisible(boton);
  await tester.pumpAndSettle();
  await tester.tap(boton);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ServicioCuentas.instancia.limpiar();
    AlmacenPedidos.instancia.limpiar();
  });

  testWidgets('la búsqueda ignora tildes y se puede limpiar', (tester) async {
    await entrar(tester);
    await tester.enterText(find.byKey(const Key('campo_busqueda')), 'platano');
    await tester.pumpAndSettle();
    expect(find.text('Plátano verde'), findsOneWidget);
    expect(find.text('Papa chola'), findsNothing);

    await tester.enterText(find.byKey(const Key('campo_busqueda')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No encontramos productos'), findsOneWidget);
    await tocar(tester, find.text('Ver todos'));
    expect(find.text('Papa chola'), findsOneWidget);
  });

  testWidgets('los filtros y las categorías muestran solo lo elegido', (
    tester,
  ) async {
    await entrar(tester);
    await tocar(tester, find.widgetWithText(ChoiceChip, 'Frutas'));
    expect(find.text('Mango'), findsOneWidget);
    expect(find.text('Papa chola'), findsNothing);

    await tocar(tester, find.text('Categorías'));
    await verMasCategorias(tester);
    await tester.scrollUntilVisible(
      find.text('Lácteos'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tocar(tester, find.text('Lácteos'));
    expect(find.text('Queso fresco'), findsOneWidget);
    expect(find.text('Mango'), findsNothing);
  });

  testWidgets('categorías muestra todas, con cantidad y descripción', (
    tester,
  ) async {
    await entrar(tester);
    await tocar(tester, find.text('Categorías'));
    expect(find.text('Explora por categorías'), findsOneWidget);
    // Al entrar solo hay cuatro; el resto sale con "Mostrar más".
    expect(find.text('Café y cacao'), findsNothing);
    await verMasCategorias(tester);
    for (final texto in ['Queso fresco, quesillo y leche', 'Café y cacao']) {
      await tester.scrollUntilVisible(
        find.text(texto),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(texto), findsOneWidget);
    }
  });

  testWidgets('lo agregado al carrito se pide y sale en Pedidos', (
    tester,
  ) async {
    await entrar(tester);
    final mas = find.byTooltip('Agregar Papa chola al carrito');
    await tocar(tester, mas);
    await tocar(tester, mas);
    await tocar(tester, find.byTooltip('Mi carrito'));
    expect(find.text(r'Total: $0,90'), findsOneWidget);

    await tocar(tester, find.text('Hacer pedido'));
    await tocar(tester, find.text('Confirmar compra'));
    expect(find.text('¡Pedido enviado!'), findsOneWidget);
    expect(find.bySemanticsLabel('Canasta con tu pedido'), findsOneWidget);
    await tocar(tester, find.text('Ver mis pedidos'));

    expect(find.text('Mis pedidos'), findsOneWidget);
    expect(find.text(r'Total $0,90'), findsOneWidget);
    expect(AlmacenPedidos.instancia.pedidas(productosEjemplo.first.id), 2);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Fresco de Loja'), findsOneWidget);
    // El carrito quedó vacío.
    await tocar(tester, find.byTooltip('Mi carrito'));
    expect(find.text('Carrito vacío'), findsOneWidget);
  });

  testWidgets('el carrito suma, resta y elimina productos', (tester) async {
    await entrar(tester);
    await tocar(tester, find.byTooltip('Agregar Papa chola al carrito'));
    await tocar(tester, find.byTooltip('Agregar Mango al carrito'));
    await tocar(tester, find.byTooltip('Mi carrito'));
    expect(find.text(r'Total: $0,95'), findsOneWidget);

    await tocar(tester, find.byTooltip('Sumar uno de Mango'));
    expect(find.text(r'Total: $1,45'), findsOneWidget);
    await tocar(tester, find.byTooltip('Eliminar Mango'));
    expect(find.text(r'Total: $0,45'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Al cancelar no se envía nada.
    await tocar(tester, find.text('Hacer pedido'));
    expect(find.text('Resumen de tu compra'), findsOneWidget);
    await tocar(tester, find.text('Volver'));
    expect(AlmacenPedidos.instancia.pedidas(productosEjemplo.first.id), 0);
  });

  testWidgets(
    'el perfil lleva al historial y ya no a favoritos ni configuración',
    (tester) async {
      await entrar(tester);
      await tocar(tester, find.text('Perfil'));
      expect(find.text('Mi Perfil'), findsOneWidget);
      expect(find.text('Persona de Prueba'), findsOneWidget);
      // Los favoritos siguen en el corazón junto al carrito.
      expect(find.text('Mis Productos Favoritos'), findsNothing);
      expect(find.text('Configuración'), findsNothing);

      await tocar(tester, find.text('Historial de Pedidos'));
      expect(find.text('Mis pedidos'), findsOneWidget);
    },
  );

  testWidgets('el corazón junto al carrito muestra los favoritos', (
    tester,
  ) async {
    await entrar(tester);
    await tocar(tester, find.byTooltip('Mis favoritos'));
    expect(find.textContaining('Aún no tienes favoritos'), findsOneWidget);
    await tocar(tester, find.byTooltip('Ver todos'));
    expect(find.text('Papa chola'), findsOneWidget);
  });

  testWidgets('se puede pedir por libra o por unidad', (tester) async {
    await entrar(tester);
    await tocar(tester, find.text('Papa chola'));
    expect(find.text(r'$0,45 por libra'), findsOneWidget);

    await tocar(tester, find.text('Por unidad'));
    expect(find.text(r'$0,10 por unidad'), findsOneWidget);
    expect(find.text('Disponibles: 200'), findsOneWidget);
    await tocar(tester, find.byTooltip('Agregar una unidad'));
    expect(find.text(r'Total $0,20'), findsOneWidget);

    await tocar(tester, find.text('Hacer pedido'));
    await tocar(tester, find.text('Confirmar compra'));
    expect(find.text('¡Pedido enviado!'), findsOneWidget);
    // Las existencias de cada forma de venta van por separado.
    final papa = productosEjemplo.first;
    expect(AlmacenPedidos.instancia.pedidas(papa.id), 0);
    expect(AlmacenPedidos.instancia.pedidas('${papa.id}#unidad'), 2);
  });

  testWidgets('compartir copia el texto del producto', (tester) async {
    String? copiado;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (llamada) async {
        if (llamada.method == 'Clipboard.setData') {
          copiado = (llamada.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await entrar(tester);
    await tocar(tester, find.text('Papa chola'));
    await tocar(tester, find.byTooltip('Compartir'));
    await tocar(tester, find.text('Copiar texto'));
    expect(find.text('Texto copiado para compartir'), findsOneWidget);
    expect(copiado, contains(r'$0,45 por libra'));
  });

  testWidgets('compartir ofrece otras aplicaciones con el mensaje', (
    tester,
  ) async {
    final falso = _CompartidorFalso();
    Compartidor.instancia = falso;
    addTearDown(() => Compartidor.instancia = const Compartidor());
    await entrar(tester);
    await tocar(tester, find.text('Papa chola'));

    for (final (opcion, destino) in [
      ('WhatsApp', 'wa.me'),
      ('Correo', 'mailto:'),
      ('X', 'twitter.com/intent'),
    ]) {
      await tocar(tester, find.byTooltip('Compartir'));
      await tocar(tester, find.text(opcion));
      final enlace = falso.enlaces.last.toString();
      expect(enlace, contains(destino));
      expect(Uri.decodeComponent(enlace), contains(r'$0,45 por libra'));
    }

    await tocar(tester, find.byTooltip('Compartir'));
    await tocar(tester, find.text('Más apps'));
    expect(falso.menu, contains('Papa chola'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('el lápiz del perfil permite cambiar los datos', (tester) async {
    await entrar(tester);
    await tocar(tester, find.text('Perfil'));
    await tocar(tester, find.byTooltip('Editar perfil'));

    // Un nombre vacío o un teléfono mal escrito no se guardan.
    await tester.enterText(find.byKey(const Key('perfil_nombre')), ' ');
    await tester.enterText(find.byKey(const Key('perfil_telefono')), '12');
    await tocar(tester, find.text('Guardar cambios'));
    expect(find.text('Escribe tu nombre'), findsOneWidget);
    expect(find.text('Revisa tu teléfono'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('perfil_nombre')),
      'Persona Cambiada',
    );
    await tester.enterText(
      find.byKey(const Key('perfil_telefono')),
      '0900000000',
    );
    await tester.enterText(
      find.byKey(const Key('perfil_sector')),
      'Sector de ejemplo',
    );
    await tocar(tester, find.text('Guardar cambios'));
    expect(find.text('Perfil actualizado'), findsOneWidget);
    expect(find.text('Persona Cambiada'), findsOneWidget);
    expect(find.text('0900000000'), findsOneWidget);
    expect(find.text('Sector de ejemplo'), findsOneWidget);

    // Siguen ahí al salir y volver a entrar.
    await cerrarSesion(tester);
    await tocar(tester, find.text('Iniciar sesión').first);
    await ingresar(tester);
    await tocar(tester, find.text('Perfil'));
    expect(find.text('Persona Cambiada'), findsOneWidget);
  });

  testWidgets('cerrar sesión está al final del perfil', (tester) async {
    await entrar(tester);
    await tocar(tester, find.text('Perfil'));
    // Está al final de la lista, hay que bajar hasta él.
    await tester.scrollUntilVisible(
      find.text('Cerrar sesión'),
      200,
      scrollable: find.descendant(
        of: find.byType(PestanaPerfil),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Cerrar sesión'), findsOneWidget);
  });

  testWidgets('con letra grande la cuadrícula no se desborda', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await entrar(tester);
    expect(find.text('Papa chola'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
