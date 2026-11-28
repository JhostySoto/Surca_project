/// Categorías de producto. El nombre coincide con el valor guardado en la base de datos.
enum Categoria {
  hortalizas('Hortalizas'),
  tuberculos('Tubérculos'),
  cereales('Cereales y granos'),
  frutas('Frutas'),
  lacteos('Lácteos'),
  otros('Otros');

  const Categoria(this.etiqueta);

  /// Texto que ve la persona en la app.
  final String etiqueta;
}

/// Producto del catálogo. Es inmutable: para cambiarlo se crea una copia con [copyWith].
class Producto {
  const Producto({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.productor,
    required this.precioCentavos,
    required this.unidad,
    required this.descripcion,
    required this.imagen,
    required this.cantidadDisponible,
    this.esFavorito = false,
  });

  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
    id: json['id'] as String,
    nombre: json['nombre'] as String,
    categoria: Categoria.values.byName(json['categoria'] as String),
    productor: json['productor'] as String,
    precioCentavos: json['precio_centavos'] as int,
    unidad: json['unidad'] as String,
    descripcion: json['descripcion'] as String,
    imagen: json['imagen'] as String,
    cantidadDisponible: json['cantidad_disponible'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'categoria': categoria.name,
    'productor': productor,
    'precio_centavos': precioCentavos,
    'unidad': unidad,
    'descripcion': descripcion,
    'imagen': imagen,
    'cantidad_disponible': cantidadDisponible,
  };

  final String id;
  final String nombre;
  final Categoria categoria;
  final String productor;

  /// Precio en centavos de dólar (enteros, para no tener errores de redondeo).
  final int precioCentavos;
  final String unidad;
  final String descripcion;

  /// Ruta de la ilustración del producto.
  final String imagen;

  /// Unidades que el productor tiene para vender.
  final int cantidadDisponible;
  final bool esFavorito;

  /// Ejemplo: "$0,45 por libra".
  String get precioTexto {
    final dolares = (precioCentavos / 100)
        .toStringAsFixed(2)
        .replaceAll('.', ',');
    return '\$$dolares por $unidad';
  }

  Producto copyWith({bool? esFavorito}) {
    return Producto(
      id: id,
      nombre: nombre,
      categoria: categoria,
      productor: productor,
      precioCentavos: precioCentavos,
      unidad: unidad,
      descripcion: descripcion,
      imagen: imagen,
      cantidadDisponible: cantidadDisponible,
      esFavorito: esFavorito ?? this.esFavorito,
    );
  }
}
