// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get seccionCatalogo => 'Catálogo';

  @override
  String get seccionCategorias => 'Categorías';

  @override
  String get seccionPedidos => 'Pedidos';

  @override
  String get seccionPerfil => 'Perfil';

  @override
  String get perfilActualizado => 'Perfil actualizado';

  @override
  String enTuCarrito(String producto) {
    return '$producto en tu carrito';
  }

  @override
  String sinMasUnidades(String producto) {
    return 'No quedan más unidades de $producto';
  }

  @override
  String favoritoAgregado(String producto) {
    return '$producto agregado a tus favoritos';
  }

  @override
  String favoritoQuitado(String producto) {
    return '$producto quitado de tus favoritos';
  }

  @override
  String get bienvenido => 'Bienvenido';

  @override
  String bienvenidoNombre(String nombre) {
    return 'Bienvenido, $nombre';
  }

  @override
  String get frescoDeLoja => 'Fresco de Loja';

  @override
  String get verTodos => 'Ver todos';

  @override
  String get misFavoritos => 'Mis favoritos';

  @override
  String get miCarrito => 'Mi carrito';

  @override
  String get buscarSugerencia => 'Buscar papa, queso, frutas…';

  @override
  String get borrarBusqueda => 'Borrar búsqueda';

  @override
  String get productores => 'Productores';

  @override
  String productorConProductos(String nombre, int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad productos',
      one: '1 producto',
    );
    return '$nombre, $_temp0';
  }

  @override
  String get filtroTodos => 'Todos';

  @override
  String get filtroFavoritos => 'Favoritos';

  @override
  String get sinFavoritos =>
      'Aún no tienes favoritos.\nAbre un producto y toca el corazón.';

  @override
  String get sinResultados => 'No encontramos productos';

  @override
  String get cargandoCatalogo => 'Cargando el catálogo…';

  @override
  String get catalogoVacioTitulo => 'No hay productos todavía';

  @override
  String get catalogoVacioTexto =>
      'Vuelve pronto: los productores están publicando.';

  @override
  String get mostrarTodo => 'Mostrar todo';

  @override
  String get mostrarMenos => 'Mostrar menos';

  @override
  String agregarAlCarrito(String producto) {
    return 'Agregar $producto al carrito';
  }

  @override
  String get categoriaHortalizas => 'Hortalizas';

  @override
  String get categoriaTuberculos => 'Tubérculos';

  @override
  String get categoriaLegumbres => 'Legumbres';

  @override
  String get categoriaCereales => 'Cereales y granos';

  @override
  String get categoriaFrutas => 'Frutas';

  @override
  String get categoriaHierbas => 'Hierbas y especias';

  @override
  String get categoriaLacteos => 'Lácteos';

  @override
  String get categoriaHuevos => 'Huevos';

  @override
  String get categoriaCarnes => 'Carnes';

  @override
  String get categoriaCafe => 'Café y cacao';

  @override
  String get categoriaDulces => 'Miel y panela';

  @override
  String get categoriaOtros => 'Otros';
}
