/// Rutas de las imágenes empaquetadas. Es el único lugar donde se escriben.
abstract final class Rutas {
  static const _imagenes = 'assets/images';

  static const logo = '$_imagenes/logo_surca.png';

  /// Una de las piezas con las que se arma el logo.
  static String piezaLogo(String nombre) => '$_imagenes/logo/$nombre.png';

  static const _productos = '$_imagenes/productos';
  static const papa = '$_productos/papa.jpg';
  static const mango = '$_productos/mango.jpg';
  static const platano = '$_productos/platano.jpg';
  static const queso = '$_productos/queso.jpg';
  static const huevos = '$_productos/huevos.jpg';
}
