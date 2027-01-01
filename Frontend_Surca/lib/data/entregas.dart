/// Entregas a domicilio: dónde se entrega, quién lleva el pedido y las
/// estrellas del repartidor. Solo existe con el servidor y el cambio 015.
library;

import 'package:flutter/foundation.dart';

import 'api_simulada.dart';
import 'nube/nube.dart';
import 'servicio_cuentas.dart';

/// Lo que el comprador escribe para que le lleven la compra.
typedef DatosEntrega = ({
  String direccion,
  String canton,
  String telefono,

  /// 'al_recibir' o 'transferencia'.
  String pago,
});

/// Cómo va la entrega de un pedido propio.
typedef EntregaPedido = ({
  String direccion,
  String canton,
  String telefono,

  /// Vacío mientras nadie lo haya tomado.
  String repartidor,

  /// Las que puso el comprador, o 0.
  int estrellas,
});

/// Un viaje del repartidor: lo de un comprador en un mismo productor.
typedef Viaje = ({
  String id,
  List<({String texto, int centavos})> productos,
  String finca,
  String origen,
  String direccion,
  String canton,
  String pago,

  /// El nombre y el celular llegan vacíos hasta que se toma el viaje.
  String cliente,
  String telefono,
  DateTime? entregadoEn,
});

/// Lo que ve un repartidor.
typedef Repartos = ({
  List<Viaje> disponibles,
  Viaje? actual,
  List<Viaje> hechas,

  /// Promedio de sus calificaciones, o null si todavía no tiene.
  double? estrellas,
  int opiniones,
});

/// Qué le falta a la dirección, o null si está completa.
String? faltaEnEntrega(DatosEntrega d) {
  if (d.canton.isEmpty) return 'Elige la provincia y el cantón de entrega.';
  if (d.direccion.trim().length < 5) return 'Escribe la dirección de entrega.';
  if (!RegExp(r'^0\d{9}$').hasMatch(d.telefono.trim())) {
    return 'Escribe un celular de 10 números.';
  }
  return null;
}

/// Las entregas de los pedidos de quien compra.
class Entregas extends ChangeNotifier {
  Entregas._();

  static final instancia = Entregas._();

  /// Lo elegido al confirmar la compra; se guarda en cada pedido que salga.
  static DatosEntrega? elegida;

  Map<String, EntregaPedido> _porPedido = const {};
  bool _activo = false;

  bool get activo => _activo;

  EntregaPedido? de(String pedidoId) => _porPedido[pedidoId];

  /// La última dirección usada, para no escribirla de nuevo.
  EntregaPedido? get ultima =>
      _porPedido.values.where((e) => e.direccion.isNotEmpty).firstOrNull;

  static NubeConEntregas? get _nube {
    final nube = Nube.instancia;
    if (nube is! NubeConEntregas || nube.uid == null) return null;
    return ServicioCuentas.instancia.usuarioActual == null ? null : nube;
  }

  /// Si falla se queda con lo que había: no debe tapar los pedidos.
  Future<void> cargar() async {
    await Future<void>.value();
    final nube = _nube;
    if (nube == null) {
      _activo = false;
      _porPedido = const {};
    } else {
      try {
        final datos = await nube.misEntregas();
        _activo = datos.activo;
        _porPedido = datos.entregas;
      } on ApiException {
        return;
      }
    }
    notifyListeners();
  }

  Future<void> guardar(String pedidoId, DatosEntrega datos) async {
    await _nube?.guardarEntrega(pedidoId, datos);
    await cargar();
  }

  Future<void> calificar(String pedidoId, int estrellas) async {
    await _nube?.calificarRepartidor(pedidoId, estrellas);
    await cargar();
  }
}
