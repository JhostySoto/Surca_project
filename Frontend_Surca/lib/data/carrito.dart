import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import 'claves.dart';

/// Un producto en el carrito.
class LineaCarrito {
  LineaCarrito(this.producto, this.cantidad) : clave = nuevaClave();

  final Producto producto;
  int cantidad;

  /// Identifica el pedido de esta línea. Si hay que reintentar se manda la
  /// misma, para que no se guarde dos veces. Cambia si cambia la cantidad.
  String clave;

  int get totalCentavos => producto.precioCentavos * cantidad;
}

/// Lo que la persona va juntando antes de pedir. Vive mientras dura la sesión.
class Carrito extends ChangeNotifier {
  final Map<String, LineaCarrito> _lineas = {};

  List<LineaCarrito> get lineas => List.unmodifiable(_lineas.values);

  bool get vacio => _lineas.isEmpty;

  int get unidades => _lineas.values.fold(0, (suma, l) => suma + l.cantidad);

  int get totalCentavos =>
      _lineas.values.fold(0, (suma, l) => suma + l.totalCentavos);

  /// Suma una unidad. Devuelve false si ya no quedan más de [disponibles].
  bool agregar(Producto producto, {required int disponibles}) {
    final linea = _lineas[producto.id];
    if ((linea?.cantidad ?? 0) >= disponibles) return false;
    if (linea == null) {
      _lineas[producto.id] = LineaCarrito(producto, 1);
    } else {
      linea.cantidad++;
      linea.clave = nuevaClave();
    }
    notifyListeners();
    return true;
  }

  /// Resta una unidad y saca el producto si llega a cero.
  void restar(String productoId) {
    final linea = _lineas[productoId];
    if (linea == null) return;
    if (linea.cantidad <= 1) {
      _lineas.remove(productoId);
    } else {
      linea.cantidad--;
      linea.clave = nuevaClave();
    }
    notifyListeners();
  }

  void quitar(String productoId) {
    if (_lineas.remove(productoId) != null) notifyListeners();
  }
}

/// Ejemplo: 135 centavos se muestra como "$1,35".
String dinero(int centavos) =>
    '\$${(centavos / 100).toStringAsFixed(2).replaceAll('.', ',')}';
