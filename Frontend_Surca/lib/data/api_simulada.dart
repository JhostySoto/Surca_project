import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/demanda.dart';
import '../models/pedido.dart';
import '../models/producto.dart';
import '../recursos/imagenes.dart';
import 'almacen_pedidos.dart';
import 'almacen_productores.dart';
import 'almacen_productos.dart';
import 'cache_catalogo.dart';
import 'nube/nube.dart';
import 'productos_ejemplo.dart';
import 'servicio_cuentas.dart';
import '../l10n/traductor.dart';

/// Qué debe responder la API simulada. Sirve para mostrar cada estado en la demo.
enum ModoSimulado {
  datos('Con datos'),
  vacio('Sin resultados'),
  error('Error de conexión');

  const ModoSimulado(this._etiqueta);

  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// Error que la app le puede explicar a la persona.
class ApiException implements Exception {
  const ApiException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// No se pudo llegar al servidor. Solo ante esto se muestra la copia guardada.
class SinConexion extends ApiException {
  const SinConexion(super.mensaje);
}

/// El correo o la contraseña no coinciden. Cuenta para el límite de intentos.
class CredencialesInvalidas extends ApiException {
  const CredencialesInvalidas(super.mensaje);
}

/// No se pudo crear la cuenta porque el correo ya está en uso. No lleva mensaje
/// para que la pantalla no diga quién está registrado.
class CorreoEnUso extends ApiException {
  const CorreoEnUso() : super('');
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

  /// Con fecha cuando lo que se ve es la copia guardada en el teléfono; null
  /// cuando el catálogo viene del servidor.
  final copiaDesde = ValueNotifier<DateTime?>(null);

  /// La API de verdad, cuando la app está conectada a ella y hay sesión. Sin
  /// ella todo lo de abajo es simulado.
  NubeConPedidos? get _servidor {
    final nube = Nube.instancia;
    return nube is NubeConPedidos && nube.uid != null ? nube : null;
  }

  /// Simula la red: espera y, según el modo, falla o devuelve el texto JSON.
  Future<String> _responder(String conDatos, String vacio) async {
    final modoPedido = modo;
    await Future<void>.delayed(demora);
    switch (modoPedido) {
      case ModoSimulado.error:
        throw ApiException(
          'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.'.tr,
        );
      case ModoSimulado.vacio:
        return vacio;
      case ModoSimulado.datos:
        return conDatos;
    }
  }

  /// GET /api/productos
  Future<List<Producto>> obtenerProductos() async {
    final servidor = _servidor;
    if (servidor != null) return _delServidor(servidor);
    final modoPedido = modo;
    final cuerpo = await _responder(
      jsonEncode([for (final p in productosEjemplo) p.toJson()]),
      '[]',
    );
    final nube = Nube.instancia;
    var enLinea = <Producto>[];
    if (nube != null && nube.uid != null && modoPedido == ModoSimulado.datos) {
      // Lo que publicaron los productores desde sus teléfonos, en línea. Las
      // reglas solo dejan leerlo con sesión: sin cuenta quedan los de ejemplo.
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

  /// Pide el catálogo y guarda la copia. Sin red devuelve la última que haya.
  Future<List<Producto>> _delServidor(NubeConPedidos servidor) async {
    final cache = CacheCatalogo.instancia;
    try {
      final catalogo = [for (final p in await servidor.productos()) p.producto];
      final locales = await servidor.perfiles();
      AlmacenProductores.instancia.cargarRemotos([
        for (final p in locales) p.perfil,
      ]);
      await cache?.guardar(catalogo, locales);
      copiaDesde.value = null;
      return catalogo;
    } on SinConexion {
      final copia = await cache?.leer();
      if (copia == null) rethrow;
      AlmacenProductores.instancia.cargarRemotos([
        for (final p in copia.locales) p.perfil,
      ]);
      copiaDesde.value = copia.fecha;
      return copia.productos;
    }
  }

  /// GET /api/mis-productos
  Future<List<Producto>> obtenerMisProductos() async {
    if (_servidor != null) return _propios();
    final modoPedido = modo;
    await _responder('', '');
    if (modoPedido == ModoSimulado.vacio) return [];
    return _propios();
  }

  /// Los productos de quien tiene la sesión abierta, sin esperar.
  Future<List<Producto>> _propios() async {
    final servidor = _servidor;
    if (servidor != null) {
      final propios = await servidor.misProductos();
      AlmacenProductos.instancia.guardarDeLaNube(propios);
      return propios;
    }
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

  /// PUT /api/productos/{id}: cambia el nombre, el precio y las existencias.
  Future<Producto> actualizarProducto(Producto producto) async {
    final servidor = _servidor;
    if (servidor != null) return servidor.cambiarProducto(producto);
    await Future<void>.delayed(demora);
    if (modo == ModoSimulado.error) {
      throw ApiException(
        'No pudimos conectarnos. Necesitas internet para guardar los cambios.'
            .tr,
      );
    }
    if (producto.nombre.trim().length < 2) {
      throw ApiException('Escribe el nombre del producto.'.tr);
    }
    for (final opcion in producto.opciones) {
      if (opcion.precioCentavos <= 0 || opcion.cantidadDisponible < 0) {
        throw ApiException('Revisa el precio y la cantidad.'.tr);
      }
    }
    final nube = Nube.instancia;
    final uid = nube?.uid;
    if (nube != null && uid != null) {
      await nube.guardarProducto(uid, producto);
    } else {
      AlmacenProductos.instancia.reemplazar(producto);
    }
    return producto;
  }

  /// DELETE /api/productos/{id}
  Future<void> eliminarProducto(String id) async {
    final servidor = _servidor;
    if (servidor != null) return servidor.eliminarProducto(servidor.uid!, id);
    await Future<void>.delayed(demora);
    if (modo == ModoSimulado.error) {
      throw ApiException(
        'No pudimos conectarnos. Necesitas internet para eliminarlo.'.tr,
      );
    }
    final nube = Nube.instancia;
    final uid = nube?.uid;
    if (nube != null && uid != null) {
      await nube.eliminarProducto(uid, id);
    } else {
      AlmacenProductos.instancia.quitar(id);
    }
  }

  /// GET /api/pedidos-recibidos: los pedidos de los productos del productor.
  Future<List<PedidoRecibido>> obtenerPedidosRecibidos() async {
    final servidor = _servidor;
    if (servidor != null) return servidor.pedidosRecibidos();
    final modoPedido = modo;
    await _responder('', '');
    if (modoPedido == ModoSimulado.vacio) return [];
    final ids = {for (final p in await _propios()) p.id};
    return AlmacenPedidos.instancia.paraProductos(ids);
  }

  /// PATCH /api/pedidos/{id}: el productor confirma, rechaza o entrega.
  Future<void> cambiarEstadoPedido(String id, EstadoPedido estado) async {
    final servidor = _servidor;
    if (servidor != null) return servidor.cambiarEstadoPedido(id, estado);
    await Future<void>.delayed(demora);
    if (modo == ModoSimulado.error) {
      throw ApiException(
        'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.'.tr,
      );
    }
    if (!AlmacenPedidos.instancia.cambiarEstado(id, estado)) {
      throw ApiException('No encontramos ese pedido.'.tr);
    }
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
    final servidor = _servidor;
    if (servidor != null) {
      return servidor.publicarProducto(
        nombre: nombre,
        categoria: categoria,
        precioCentavos: precioCentavos,
        unidad: unidad,
        cantidad: cantidad,
        descripcion: descripcion,
        imagen: imagen,
        claveIdempotencia: claveIdempotencia,
      );
    }
    await Future<void>.delayed(demora);
    if (modo == ModoSimulado.error) {
      throw ApiException(
        'No pudimos conectarnos. Necesitas internet para publicar.'.tr,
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
      throw ApiException('Escribe el nombre del producto.'.tr);
    }
    if (precioCentavos <= 0 || cantidad < 0) {
      throw ApiException('Revisa el precio y la cantidad.'.tr);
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
    final servidor = _servidor;
    if (servidor != null) return servidor.misPedidos();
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
    final servidor = _servidor;
    if (servidor != null) {
      return servidor.crearPedido(
        producto: producto,
        cantidad: cantidad,
        claveIdempotencia: claveIdempotencia,
      );
    }
    await Future<void>.delayed(demora);
    if (modo == ModoSimulado.error) {
      throw ApiException(
        'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.'.tr,
      );
    }
    final almacen = AlmacenPedidos.instancia;
    final comprador = _comprador;
    final repetido = almacen.buscar(comprador, claveIdempotencia);
    if (repetido != null) return repetido;

    final quedan = disponibles(producto);
    if (cantidad <= 0) {
      throw ApiException('Elige al menos una unidad.'.tr);
    }
    if (cantidad > quedan) {
      throw ApiException(
        'Solo quedan {0}. Cambia la cantidad.'.trCon([quedan]),
      );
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
      productor: producto.productor,
    );
    almacen.guardar((
      comprador: comprador,
      compradorNombre:
          ServicioCuentas.instancia.usuarioActual?.nombre ?? 'Comprador'.tr,
      productoId: producto.id,
      claveIdempotencia: claveIdempotencia,
      pedido: pedido,
    ));
    return pedido;
  }

  /// GET /api/demanda?producto=&semanas=2
  /// Devuelve null cuando todavía no hay estimación para el producto.
  Future<DemandaEstimada?> obtenerDemanda(String productoId) async {
    // Con la API llegan las estimaciones guardadas, nunca las de ejemplo.
    if (_servidor case final servidor?) {
      for (final p in await servidor.misProductos()) {
        if (p.id == productoId) return servidor.leerDemanda(p);
      }
      return null;
    }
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

  static const _pedidosJson =
      '''
[
  {"id": "s1", "producto": "Papa chola", "productor": "Finca La Esperanza", "imagen": "${Imagenes.papa}",
   "cantidad": 5, "unidad": "libra", "precio_unitario_centavos": 45, "total_centavos": 225, "estado": "enviado",
   "creado_en": "2026-11-25"},
  {"id": "s2", "producto": "Mango", "productor": "Hacienda San Pedro", "imagen": "${Imagenes.mango}",
   "cantidad": 6, "unidad": "unidad", "precio_unitario_centavos": 50, "total_centavos": 300, "estado": "confirmado",
   "creado_en": "2026-11-23"},
  {"id": "s3", "producto": "Huevos de campo", "productor": "Granja El Mirador", "imagen": "${Imagenes.huevos}",
   "cantidad": 1, "unidad": "cubeta", "precio_unitario_centavos": 450, "total_centavos": 450, "estado": "entregado",
   "creado_en": "2026-11-18"}
]
''';
}
