import '../models/producto.dart';

/// Un producto publicado desde la app y la cuenta que lo publicó.
typedef ProductoPublicado = ({
  String correo,
  String claveIdempotencia,
  Producto producto,
});

/// Productos publicados mientras no exista la API real. Viven SOLO EN MEMORIA.
class AlmacenProductos {
  AlmacenProductos._();

  static final instancia = AlmacenProductos._();

  final List<ProductoPublicado> _publicados = [];

  /// Devuelve el producto ya publicado con esa clave, si existe.
  Producto? buscar(String correo, String clave) {
    for (final p in _publicados) {
      if (p.correo == correo && p.claveIdempotencia == clave) return p.producto;
    }
    return null;
  }

  void guardar(ProductoPublicado nuevo) => _publicados.add(nuevo);

  /// Todos, del más reciente al más antiguo.
  List<Producto> todos() => [for (final p in _publicados.reversed) p.producto];

  /// Los de una cuenta, del más reciente al más antiguo.
  List<Producto> de(String correo) => [
    for (final p in _publicados.reversed)
      if (p.correo == correo) p.producto,
  ];

  /// Borra todo. Lo usan las pruebas.
  void limpiar() => _publicados.clear();
}
