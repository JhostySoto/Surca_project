import 'dart:ui';

/// Rutas de las imágenes empaquetadas. Es el único lugar donde se escriben.
abstract final class Imagenes {
  static const _imagenes = 'assets/images';

  /// El logotipo grande, para la animación de la bienvenida.
  static const logo = '$_imagenes/logo_surca.png';

  /// El logotipo de interfaz, con variantes en 2.0x/ y 3.0x/ que Flutter elige
  /// solo según la densidad de la pantalla.
  static const marca = '$_imagenes/marca/logo.png';
  static const marcaOscura = '$_imagenes/marca/logo_oscuro.png';

  /// La versión del logotipo que se distingue sobre el fondo del modo actual.
  static String marcaPara(Brightness brillo) =>
      brillo == Brightness.dark ? marcaOscura : marca;

  static const campoTierra = '$_imagenes/campo_tierra.webp';
  static const campoNubes = '$_imagenes/campo_nubes.webp';
  static const campoGente = '$_imagenes/campo_gente.webp';

  /// Una de las piezas con las que se arma el logo.
  static String piezaLogo(String nombre) => '$_imagenes/logo/$nombre.png';

  static const _productos = '$_imagenes/productos';
  static const papa = '$_productos/papa.jpg';
  static const mango = '$_productos/mango.jpg';
  static const platano = '$_productos/platano.jpg';
  static const queso = '$_productos/queso.jpg';
  static const huevos = '$_productos/huevos.jpg';
}
