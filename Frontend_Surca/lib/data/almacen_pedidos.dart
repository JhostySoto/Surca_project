import '../models/pedido.dart';

/// Un pedido hecho desde la app, con quién lo hizo y de qué producto es.
typedef PedidoGuardado = ({
  String comprador,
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

  /// Unidades de un producto que ya se pidieron.
  int pedidas(String productoId) => _pedidos
      .where((g) => g.productoId == productoId)
      .fold(0, (suma, g) => suma + g.pedido.cantidad);

  /// Borra todo. Lo usan las pruebas.
  void limpiar() => _pedidos.clear();
}
