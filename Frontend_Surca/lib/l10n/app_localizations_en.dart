// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get seccionCatalogo => 'Catalog';

  @override
  String get seccionCategorias => 'Categories';

  @override
  String get seccionPedidos => 'Orders';

  @override
  String get seccionPerfil => 'Profile';

  @override
  String get perfilActualizado => 'Profile updated';

  @override
  String enTuCarrito(String producto) {
    return '$producto added to your cart';
  }

  @override
  String sinMasUnidades(String producto) {
    return 'No more units of $producto left';
  }

  @override
  String favoritoAgregado(String producto) {
    return '$producto added to your favorites';
  }

  @override
  String favoritoQuitado(String producto) {
    return '$producto removed from your favorites';
  }

  @override
  String get bienvenido => 'Welcome';

  @override
  String bienvenidoNombre(String nombre) {
    return 'Welcome, $nombre';
  }

  @override
  String get frescoDeLoja => 'Fresh from Loja';

  @override
  String get verTodos => 'View all';

  @override
  String get misFavoritos => 'My favorites';

  @override
  String get miCarrito => 'My cart';

  @override
  String get buscarSugerencia => 'Search potatoes, cheese, fruit…';

  @override
  String get borrarBusqueda => 'Clear search';

  @override
  String get productores => 'Producers';

  @override
  String get filtroMas => 'More';

  @override
  String get masCategorias => 'More categories';

  @override
  String get exploraCategorias => 'Explore by category';

  @override
  String get exploraSubtitulo => 'Fresh food straight from Loja producers';

  @override
  String get buscarCategorias => 'Search categories';

  @override
  String get explorar => 'Explore';

  @override
  String descripcionCategoria(String nombre) {
    String _temp0 = intl.Intl.selectLogic(nombre, {
      'hortalizas': 'Leafy greens, cabbages, carrots and more',
      'tuberculos': 'Potatoes, cassava, sweet potatoes and roots',
      'legumbres': 'Peas, broad beans and fresh beans',
      'cereales': 'Rice, corn and dry grains',
      'frutas': 'Mangoes, plantains and seasonal fruit',
      'hierbas': 'Cilantro, parsley and aromatic herbs',
      'lacteos': 'Fresh cheese, curd and milk',
      'huevos': 'Free-range eggs',
      'carnes': 'Chicken, pork and beef',
      'cafe': 'Local coffee and cocoa',
      'dulces': 'Honey, panela and sweets',
      'other': 'Other products',
    });
    return '$_temp0';
  }

  @override
  String mostrandoCategorias(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad categories',
      one: '1 category',
    );
    return 'Showing $_temp0';
  }

  @override
  String numeroProductos(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad products',
      one: '1 product',
    );
    return '$_temp0';
  }

  @override
  String productorConProductos(String nombre, int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad products',
      one: '1 product',
    );
    return '$nombre, $_temp0';
  }

  @override
  String get filtroTodos => 'All';

  @override
  String get filtroFavoritos => 'Favorites';

  @override
  String get sinFavoritos =>
      'You have no favorites yet.\nOpen a product and tap the heart.';

  @override
  String get sinResultados => 'No products found';

  @override
  String get cargandoCatalogo => 'Loading the catalog…';

  @override
  String get catalogoVacioTitulo => 'No products yet';

  @override
  String get catalogoVacioTexto => 'Come back soon: producers are publishing.';

  @override
  String get mostrarTodo => 'Show all';

  @override
  String get mostrarMenos => 'Show less';

  @override
  String agregarAlCarrito(String producto) {
    return 'Add $producto to cart';
  }

  @override
  String get categoriaHortalizas => 'Vegetables';

  @override
  String get categoriaTuberculos => 'Tubers';

  @override
  String get categoriaLegumbres => 'Legumes';

  @override
  String get categoriaCereales => 'Cereals and grains';

  @override
  String get categoriaFrutas => 'Fruit';

  @override
  String get categoriaHierbas => 'Herbs and spices';

  @override
  String get categoriaLacteos => 'Dairy';

  @override
  String get categoriaHuevos => 'Eggs';

  @override
  String get categoriaCarnes => 'Meat';

  @override
  String get categoriaCafe => 'Coffee and cocoa';

  @override
  String get categoriaDulces => 'Honey and panela';

  @override
  String get categoriaOtros => 'Other';

  @override
  String get logoSurca => 'Surca logo';

  @override
  String get ingresar => 'Sign in';

  @override
  String get creaCuentaContinuar => 'Create your account to continue';

  @override
  String get modoClaro => 'Light mode';

  @override
  String get modoOscuro => 'Dark mode';

  @override
  String cuentaDe(String rol) {
    String _temp0 = intl.Intl.selectLogic(rol, {
      'productor': 'Producer',
      'comprador': 'Buyer',
      'admin': 'Administrator',
      'other': '$rol',
    });
    return '$_temp0 account';
  }

  @override
  String get editarPerfil => 'Edit profile';

  @override
  String get historialPedidos => 'Order history';

  @override
  String get misProductosFavoritos => 'My favorite products';

  @override
  String get configuracion => 'Settings';

  @override
  String get cerrarSesion => 'Sign out';

  @override
  String unidadDeVenta(String unidad) {
    String _temp0 = intl.Intl.selectLogic(unidad, {
      'libra': 'pound',
      'kilo': 'kilo',
      'unidad': 'unit',
      'atado': 'bunch',
      'cubeta': 'tray',
      'litro': 'liter',
      'quintal': 'quintal',
      'other': '$unidad',
    });
    return '$_temp0';
  }

  @override
  String cantidadResultados(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad results',
      one: '1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get algoSalioMal => 'Something went wrong';

  @override
  String get problemaInesperado => 'An unexpected problem occurred.';

  @override
  String get reintentar => 'Try again';

  @override
  String get actualizar => 'Refresh';

  @override
  String get muestraTipografica => 'Type sample';

  @override
  String get muestraFrase =>
      'Fresh from Loja: pineapple, plantain and coffee for \$1.50.';

  @override
  String get pesoRegular => 'Regular (400)';

  @override
  String get pesoSeminegrita => 'Semi-bold (600)';

  @override
  String get pesoNegrita => 'Bold (700)';
}
