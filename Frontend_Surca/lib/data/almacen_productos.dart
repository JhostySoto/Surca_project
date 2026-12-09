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

  /// Los productos de quien tiene la sesión abierta, según la última lectura de
  /// la nube. Sirve para pantallas que los necesitan sin esperar.
  List<Producto> _delaNube = [];

  void guardarDeLaNube(List<Producto> productos) => _delaNube = productos;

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
    ..._delaNube,
  ];

  /// Cambia un producto ya publicado (precio, existencias).
  void reemplazar(Producto nuevo) {
    for (var i = 0; i < _publicados.length; i++) {
      final p = _publicados[i];
      if (p.producto.id != nuevo.id) continue;
      _publicados[i] = (
        correo: p.correo,
        claveIdempotencia: p.claveIdempotencia,
        producto: nuevo,
      );
    }
  }

  /// Quita un producto publicado.
  void quitar(String id) => _publicados.removeWhere((p) => p.producto.id == id);

  /// Pone el nombre actual del local en los productos de una cuenta.
  void renombrar(String correo, String nombreLocal) {
    for (var i = 0; i < _publicados.length; i++) {
      final p = _publicados[i];
      if (p.correo != correo) continue;
      _publicados[i] = (
        correo: p.correo,
        claveIdempotencia: p.claveIdempotencia,
        producto: p.producto.copyWith(productor: nombreLocal),
      );
    }
  }

  /// Borra todo. Lo usan las pruebas.
  void limpiar() {
    _publicados.clear();
    _delaNube = [];
  }
}
