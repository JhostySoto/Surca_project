import 'dart:convert';

import '../models/demanda.dart';
import '../models/pedido.dart';
import '../models/producto.dart';
import 'almacen_pedidos.dart';
import 'almacen_productores.dart';
import 'almacen_productos.dart';
import 'nube/nube.dart';
import 'productos_ejemplo.dart';
import 'servicio_cuentas.dart';

/// Qué debe responder la API simulada. Sirve para mostrar cada estado en la demo.
enum ModoSimulado {
  datos('Con datos'),
  vacio('Sin resultados'),
  error('Error de conexión');

  const ModoSimulado(this.etiqueta);

  final String etiqueta;
}

/// Error que la app le puede explicar a la persona.
class ApiException implements Exception {
  const ApiException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// API SIMULADA: devuelve JSON de ejemplo después de una espera, como lo haría
/// la API real. Todos los datos son inventados y se muestran como simulados.
class ApiSimulada {
  ApiSimulada({
    this.demora = const Duration(milliseconds: 1500),
    this.modo = ModoSimulado.datos,
  });

  final Duration demora;
  ModoSimulado modo;

  /// Simula la red: espera y, según el modo, falla o devuelve el texto JSON.
  Future<String> _responder(String conDatos, String vacio) async {
    final modoPedido = modo;
    await Future<void>.delayed(demora);
    switch (modoPedido) {
      case ModoSimulado.error:
        throw const ApiException(
          'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.',
        );
      case ModoSimulado.vacio:
        return vacio;
      case ModoSimulado.datos:
        return conDatos;
    }
  }

  /// GET /api/productos
  Future<List<Producto>> obtenerProductos() async {
    final modoPedido = modo;
    final cuerpo = await _responder(
      jsonEncode([for (final p in productosEjemplo) p.toJson()]),
      '[]',
    );
    final nube = Nube.instancia;
    var enLinea = <Producto>[];
    if (nube != null && modoPedido == ModoSimulado.datos) {
      // Lo que publicaron los productores desde sus teléfonos, en línea.
      enLinea = [for (final p in await nube.productos()) p.producto];
      AlmacenProductores.instancia.cargarRemotos([
        for (final p in await nube.perfiles()) p.perfil,
      ]);
    }
    return [
      // Primero lo que publicaron los productores desde la app.
      if (modoPedido == ModoSimulado.datos) ...[
        ...enLinea,
        ...AlmacenProductos.instancia.todos(),
      ],
      ...(jsonDecode(cuerpo) as List<dynamic>).map(
        (p) => Producto.fromJson(p as Map<String, dynamic>),
      ),
    ];
  }

  /// GET /api/mis-productos
  Future<List<Producto>> obtenerMisProductos() async {
    final modoPedido = modo;
    await _responder('', '');
    if (modoPedido == ModoSimulado.vacio) return [];
    final nube = Nube.instancia;
    final uid = nube?.uid;
    if (nube != null && uid != null) {
      final propios = [
        for (final p in await nube.productos())
          if (p.uid == uid) p.producto,
      ];
      AlmacenProductos.instancia.guardarDeLaNube(propios);
      return propios;
    }
    return AlmacenProductos.instancia.de(_comprador);
  }

  /// POST /api/productos
  ///
  /// Repetir la misma [claveIdempotencia] no publica el producto otra vez.
  Future<Producto> publicarProducto({
    required String nombre,
    required Categoria categoria,
    required int precioCentavos,
    required String unidad,
    required int cantidad,
    required String descripcion,
    required String imagen,
    required String claveIdempotencia,
  }) async {
    await Future<void>.delayed(demora);
    if (modo == ModoSimulado.error) {
      throw const ApiException(
        'No pudimos conectarnos. Necesitas internet para publicar.',
      );
    }
    final correo = _comprador;
    final almacen = AlmacenProductos.instancia;
    final repetido = almacen.buscar(correo, claveIdempotencia);
    if (repetido != null) return repetido;
    final nube = Nube.instancia;
    final uid = nube?.uid;

    // El servidor vuelve a revisar los datos aunque la app ya lo haya hecho.
    if (nombre.trim().isEmpty) {
      throw const ApiException('Escribe el nombre del producto.');
    }
    if (precioCentavos <= 0 || cantidad < 0) {
      throw const ApiException('Revisa el precio y la cantidad.');
    }
    final producto = Producto(
      id: 'u$claveIdempotencia',
      nombre: nombre.trim(),
      categoria: categoria,
      // Sale con el nombre de su local; si no lo llenó, con el de la cuenta.
      productor:
          AlmacenProductores.instancia.de(correo)?.nombreLocal ??
          ServicioCuentas.instancia.usuarioActual?.nombre ??
          'Productor de Loja',
      precioCentavos: precioCentavos,
      unidad: unidad,
      descripcion: descripcion.trim(),
      imagen: imagen,
      cantidadDisponible: cantidad,
    );
    if (nube != null && uid != null) {
      // El mismo id reemplaza al anterior: un reintento no lo duplica.
      await nube.guardarProducto(uid, producto);
      return producto;
    }
    almacen.guardar((
      correo: correo,
      claveIdempotencia: claveIdempotencia,
      producto: producto,
    ));
    return producto;
  }

  /// GET /api/pedidos
  Future<List<Pedido>> obtenerPedidos() async {
    final modoPedido = modo;
    final cuerpo = await _responder(_pedidosJson, '[]');
    return [
      // Primero los que la persona hizo desde la app.
      if (modoPedido == ModoSimulado.datos)
        ...AlmacenPedidos.instancia.de(_comprador),
      ...(jsonDecode(cuerpo) as List<dynamic>).map(
        (p) => Pedido.fromJson(p as Map<String, dynamic>),
      ),
    ];
  }

  String get _comprador =>
      ServicioCuentas.instancia.usuarioActual?.correo ?? '';

  /// Unidades que quedan de un producto.
  int disponibles(Producto producto) =>
      producto.cantidadDisponible -
      AlmacenPedidos.instancia.pedidas(producto.id);

  /// POST /api/pedidos
  ///
  /// Si llega otra vez la misma [claveIdempotencia] no se crea otro pedido:
  /// se devuelve el que ya estaba guardado.
  Future<Pedido> crearPedido({
    required Producto producto,
    required int cantidad,
    required String claveIdempotencia,
  }) async {
    await Future<void>.delayed(demora);
    if (modo == ModoSimulado.error) {
      throw const ApiException(
        'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.',
      );
    }
    final almacen = AlmacenPedidos.instancia;
    final comprador = _comprador;
    final repetido = almacen.buscar(comprador, claveIdempotencia);
    if (repetido != null) return repetido;

    final quedan = disponibles(producto);
    if (cantidad <= 0) {
      throw const ApiException('Elige al menos una unidad.');
    }
    if (cantidad > quedan) {
      throw ApiException('Solo quedan $quedan. Cambia la cantidad.');
    }
    final pedido = Pedido(
      id: claveIdempotencia,
      producto: producto.nombre,
      imagen: producto.imagen,
      cantidad: cantidad,
      unidad: producto.unidad,
      precioUnitarioCentavos: producto.precioCentavos,
      totalCentavos: producto.precioCentavos * cantidad,
      estado: EstadoPedido.enviado,
      creadoEn: DateTime.now(),
    );
    almacen.guardar((
      comprador: comprador,
      productoId: producto.id,
      claveIdempotencia: claveIdempotencia,
      pedido: pedido,
    ));
    return pedido;
  }

  /// GET /api/demanda?producto=&semanas=2
  /// Devuelve null cuando todavía no hay estimación para el producto.
  Future<DemandaEstimada?> obtenerDemanda(String productoId) async {
    final indice = productosEjemplo.indexWhere((p) => p.id == productoId);
    // Un producto recién publicado todavía no tiene ventas anteriores.
    if (indice < 0) {
      await _responder('', '');
      return null;
    }
    final producto = productosEjemplo[indice];
    final (anteriores, estimadas) = _ventasEjemplo[productoId]!;
    List<Map<String, Object>> semanas(
      List<String> inicios,
      List<int> valores,
    ) => [
      for (var i = 0; i < valores.length; i++)
        {'semana_inicio': inicios[i], 'cantidad_estimada': valores[i]},
    ];
    final cuerpo = await _responder(
      jsonEncode({
        'producto': producto.nombre,
        'imagen': producto.imagen,
        'unidad': producto.unidad,
        'generado_en': '2026-11-26',
        'semanas_anteriores': semanas([
          '2026-11-02',
          '2026-11-09',
          '2026-11-16',
          '2026-11-23',
        ], anteriores),
        'semanas': semanas(['2026-11-30', '2026-12-07'], estimadas),
      }),
      'null',
    );
    final datos = jsonDecode(cuerpo);
    if (datos == null) return null;
    return DemandaEstimada.fromJson(datos as Map<String, dynamic>);
  }

  /// Cantidades inventadas por producto: 4 semanas anteriores y 2 estimadas.
  /// Se reemplazarán por los pedidos reales y la salida del modelo.
  static const _ventasEjemplo = <String, (List<int>, List<int>)>{
    'p1': ([36, 40, 38, 42], [41, 48]),
    'p2': ([20, 18, 17, 17], [16, 14]),
    'p3': ([60, 55, 65, 60], [62, 64]),
    'p4': ([5, 6, 5, 4], [5, 5]),
    'p5': ([6, 7, 6, 5], [9, 7]),
  };

  static const _pedidosJson = '''
[
  {"id": "s1", "producto": "Papa chola", "imagen": "assets/images/productos/papa.jpg",
   "cantidad": 5, "unidad": "libra", "precio_unitario_centavos": 45, "total_centavos": 225, "estado": "enviado",
   "creado_en": "2026-11-25"},
  {"id": "s2", "producto": "Mango", "imagen": "assets/images/productos/mango.jpg",
   "cantidad": 6, "unidad": "unidad", "precio_unitario_centavos": 50, "total_centavos": 300, "estado": "confirmado",
   "creado_en": "2026-11-23"},
  {"id": "s3", "producto": "Huevos de campo", "imagen": "assets/images/productos/huevos.jpg",
   "cantidad": 1, "unidad": "cubeta", "precio_unitario_centavos": 450, "total_centavos": 450, "estado": "entregado",
   "creado_en": "2026-11-18"}
]
''';
}
