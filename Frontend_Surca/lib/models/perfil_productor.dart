/// Tipos de local que puede elegir un productor.
const tiposDeLocal = ['Finca', 'Hacienda', 'Granja', 'Huerto', 'Otro'];

/// Datos del local de un productor: lo que ven los compradores cuando tocan su
/// perfil en el catálogo.
class PerfilProductor {
  const PerfilProductor({
    required this.nombreLocal,
    required this.tipo,
    required this.origen,
    this.historia = '',
    this.telefono = '',
    this.esSimulado = false,
  });

  /// Nombre con el que sale en el catálogo. Coincide con `Producto.productor`.
  final String nombreLocal;

  /// Finca, hacienda, granja, huerto u otro.
  final String tipo;

  /// De dónde vienen los productos: sector o parroquia.
  final String origen;

  /// Cuento corto sobre el local. Es opcional.
  final String historia;

  /// Teléfono de contacto. Es opcional y lo ven los compradores.
  final String telefono;

  /// Verdadero en los locales de muestra, que no existen de verdad.
  final bool esSimulado;
}
