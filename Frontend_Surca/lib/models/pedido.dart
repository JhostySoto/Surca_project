import '../l10n/traductor.dart';

/// Estados de un pedido. El nombre coincide con el valor guardado en la base de datos.
enum EstadoPedido {
  enviado('Enviado'),
  confirmado('Confirmado'),
  rechazado('Rechazado'),
  entregado('Entregado');

  const EstadoPedido(this._etiqueta);

  /// Texto que ve la persona en la app.
  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// Pedido hecho por el comprador, tal como lo devuelve la API.
class Pedido {
  const Pedido({
    required this.id,
    required this.producto,
    required this.imagen,
    required this.cantidad,
    required this.unidad,
    required this.precioUnitarioCentavos,
    required this.totalCentavos,
    required this.estado,
    required this.creadoEn,
    this.productor = '',
  });

  factory Pedido.fromJson(Map<String, dynamic> json) => Pedido(
    id: json['id'] as String,
    producto: json['producto'] as String,
    imagen: json['imagen'] as String,
    cantidad: json['cantidad'] as int,
    unidad: json['unidad'] as String,
    precioUnitarioCentavos: json['precio_unitario_centavos'] as int,
    totalCentavos: json['total_centavos'] as int,
    estado: EstadoPedido.values.byName(json['estado'] as String),
    creadoEn: DateTime.parse(json['creado_en'] as String),
    productor: json['productor'] as String? ?? '',
  );

  final String id;
  final String producto;
  final String imagen;
  final int cantidad;
  final String unidad;

  /// Precio de cada unidad al momento de pedir. No cambia con la publicación.
  final int precioUnitarioCentavos;
  final int totalCentavos;
  final EstadoPedido estado;
  final DateTime creadoEn;

  /// Nombre de quien vende. Vacío si no se conoce.
  final String productor;

  Pedido conEstado(EstadoPedido nuevo) => Pedido(
    id: id,
    producto: producto,
    imagen: imagen,
    cantidad: cantidad,
    unidad: unidad,
    precioUnitarioCentavos: precioUnitarioCentavos,
    totalCentavos: totalCentavos,
    estado: nuevo,
    creadoEn: creadoEn,
    productor: productor,
  );

  /// Ejemplo: "$2,25".
  String get totalTexto =>
      '\$${(totalCentavos / 100).toStringAsFixed(2).replaceAll('.', ',')}';
}

/// Pedido que le llegó a un productor, con el nombre de quien lo hizo.
typedef PedidoRecibido = ({Pedido pedido, String comprador});

/// Hace cuánto pasó algo, en palabras: "hace 10 min", "hace 2 h", "hace 3 días".
String haceTiempo(DateTime fecha, {DateTime? ahora}) {
  final diferencia = (ahora ?? DateTime.now()).difference(fecha);
  if (diferencia.inMinutes < 1) return 'ahora';
  if (diferencia.inMinutes < 60) {
    return 'hace {0} min'.trCon([diferencia.inMinutes]);
  }
  if (diferencia.inHours < 24) return 'hace {0} h'.trCon([diferencia.inHours]);
  final dias = diferencia.inDays;
  return dias == 1 ? 'hace 1 día'.tr : 'hace {0} días'.trCon([dias]);
}
