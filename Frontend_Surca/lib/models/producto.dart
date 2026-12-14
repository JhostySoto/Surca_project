import '../l10n/traductor.dart';

/// Categorías de producto. El nombre coincide con el valor guardado en la base de datos.
enum Categoria {
  hortalizas('Hortalizas'),
  tuberculos('Tubérculos'),
  legumbres('Legumbres'),
  cereales('Cereales y granos'),
  frutas('Frutas'),
  hierbas('Hierbas y especias'),
  lacteos('Lácteos'),
  huevos('Huevos'),
  carnes('Carnes'),
  cafe('Café y cacao'),
  dulces('Miel y panela'),
  otros('Otros');

  const Categoria(this._etiqueta);

  /// Las que se pueden elegir. [otros] ya no se ofrece; se conserva solo para
  /// leer productos guardados antes.
  static final ofrecidas = values.where((c) => c != otros).toList();

  /// Texto que ve la persona en la app.
  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// Otra forma de vender el mismo producto, con su precio y lo que hay.
typedef Presentacion = ({
  String unidad,
  int precioCentavos,
  int cantidadDisponible,
});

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
    this.otraPresentacion,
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
    otraPresentacion: switch (json['otra_presentacion']) {
      final Map<String, dynamic> otra => (
        unidad: otra['unidad'] as String,
        precioCentavos: otra['precio_centavos'] as int,
        cantidadDisponible: otra['cantidad_disponible'] as int,
      ),
      _ => null,
    },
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
    if (otraPresentacion case final otra?)
      'otra_presentacion': {
        'unidad': otra.unidad,
        'precio_centavos': otra.precioCentavos,
        'cantidad_disponible': otra.cantidadDisponible,
      },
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
  final Presentacion? otraPresentacion;

  /// Las formas en que se puede pedir (por libra primero). La segunda lleva su
  /// propio id para que el carrito y las existencias no se mezclen.
  List<Producto> get opciones {
    final otra = otraPresentacion;
    if (otra == null) return [this];
    final segunda = Producto(
      id: '$id#${otra.unidad}',
      nombre: nombre,
      categoria: categoria,
      productor: productor,
      precioCentavos: otra.precioCentavos,
      unidad: otra.unidad,
      descripcion: descripcion,
      imagen: imagen,
      cantidadDisponible: otra.cantidadDisponible,
    );
    return otra.unidad == 'libra' ? [segunda, this] : [this, segunda];
  }

  /// Ejemplo: "$0,45 por libra".
  String get precioTexto {
    final dolares = (precioCentavos / 100)
        .toStringAsFixed(2)
        .replaceAll('.', ',');
    return '\${0} por {1}'.trCon([dolares, unidad.tr]);
  }

  Producto copyWith({
    String? nombre,
    bool? esFavorito,
    String? productor,
    int? precioCentavos,
    int? cantidadDisponible,
    Presentacion? otraPresentacion,
  }) {
    return Producto(
      id: id,
      nombre: nombre ?? this.nombre,
      categoria: categoria,
      productor: productor ?? this.productor,
      precioCentavos: precioCentavos ?? this.precioCentavos,
      unidad: unidad,
      descripcion: descripcion,
      imagen: imagen,
      cantidadDisponible: cantidadDisponible ?? this.cantidadDisponible,
      esFavorito: esFavorito ?? this.esFavorito,
      otraPresentacion: otraPresentacion ?? this.otraPresentacion,
    );
  }
}
