import '../models/pedido.dart';

/// Un pedido hecho desde la app, con quién lo hizo y de qué producto es.
typedef PedidoGuardado = ({
  String comprador,
  String compradorNombre,
  String productoId,
  String claveIdempotencia,
  Pedido pedido,
});

/// Pedidos hechos mientras no exista la API real. Viven SOLO EN MEMORIA.
class AlmacenPedidos {
  AlmacenPedidos._();

  static final instancia = AlmacenPedidos._();

  final List<PedidoGuardado> _pedidos = [];

  /// Devuelve el pedido ya guardado con esa clave, si existe.
  Pedido? buscar(String comprador, String clave) {
    for (final g in _pedidos) {
      if (g.comprador == comprador && g.claveIdempotencia == clave) {
        return g.pedido;
      }
    }
    return null;
  }

  void guardar(PedidoGuardado nuevo) => _pedidos.add(nuevo);

  /// Del más reciente al más antiguo.
  List<Pedido> de(String comprador) => [
    for (final g in _pedidos.reversed)
      if (g.comprador == comprador) g.pedido,
  ];

  /// Los pedidos que llegaron por los productos dados, del más reciente al más
  /// antiguo. La segunda presentación de un producto lleva "#" en su id.
  List<PedidoRecibido> paraProductos(Set<String> productoIds) => [
    for (final g in _pedidos.reversed)
      if (productoIds.contains(g.productoId.split('#').first))
        (pedido: g.pedido, comprador: g.compradorNombre),
  ];

  /// Cambia el estado de un pedido. Devuelve false si no existe.
  bool cambiarEstado(String id, EstadoPedido estado) {
    for (var i = 0; i < _pedidos.length; i++) {
      final g = _pedidos[i];
      if (g.pedido.id != id) continue;
      _pedidos[i] = (
        comprador: g.comprador,
        compradorNombre: g.compradorNombre,
        productoId: g.productoId,
        claveIdempotencia: g.claveIdempotencia,
        pedido: g.pedido.conEstado(estado),
      );
      return true;
    }
    return false;
  }

  /// Unidades de un producto que ya se pidieron. Un pedido rechazado devuelve
  /// sus unidades.
  int pedidas(String productoId) => _pedidos
      .where(
        (g) =>
            g.productoId == productoId &&
            g.pedido.estado != EstadoPedido.rechazado,
      )
      .fold(0, (suma, g) => suma + g.pedido.cantidad);

  /// Borra todo. Lo usan las pruebas.
  void limpiar() => _pedidos.clear();
}
