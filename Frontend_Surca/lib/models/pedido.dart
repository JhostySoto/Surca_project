/// Estados de un pedido. El nombre coincide con el valor guardado en la base de datos.
enum EstadoPedido {
  enviado('Enviado'),
  confirmado('Confirmado'),
  rechazado('Rechazado'),
  entregado('Entregado');

  const EstadoPedido(this.etiqueta);

  /// Texto que ve la persona en la app.
  final String etiqueta;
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

  /// Ejemplo: "$2,25".
  String get totalTexto =>
      '\$${(totalCentavos / 100).toStringAsFixed(2).replaceAll('.', ',')}';
}
