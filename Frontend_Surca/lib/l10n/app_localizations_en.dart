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
  String get carritoVacio => 'Empty cart';

  @override
  String get irAlCatalogo => 'Go to catalog';

  @override
  String carritoProductos(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad products',
      one: '1 product',
      zero: 'No products',
    );
    return '$_temp0';
  }

  @override
  String avisoVariosProductores(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other:
          'Your order goes to $cantidad producers. Each one confirms their part.',
      one: 'Your order goes to 1 producer.',
    );
    return '$_temp0';
  }

  @override
  String subtotalMonto(double monto) {
    final intl.NumberFormat montoNumberFormat = intl.NumberFormat.currency(
      locale: localeName,
      symbol: '\$',
      decimalDigits: 2,
      customPattern: '¤#,##0.00',
    );
    final String montoString = montoNumberFormat.format(monto);

    return 'Subtotal: $montoString';
  }

  @override
  String totalMonto(double monto) {
    final intl.NumberFormat montoNumberFormat = intl.NumberFormat.currency(
      locale: localeName,
      symbol: '\$',
      decimalDigits: 2,
      customPattern: '¤#,##0.00',
    );
    final String montoString = montoNumberFormat.format(monto);

    return 'Total: $montoString';
  }

  @override
  String precioPorUnidad(double precio, String unidad) {
    final intl.NumberFormat precioNumberFormat = intl.NumberFormat.currency(
      locale: localeName,
      symbol: '\$',
      decimalDigits: 2,
      customPattern: '¤#,##0.00',
    );
    final String precioString = precioNumberFormat.format(precio);

    return '$precioString per $unidad';
  }

  @override
  String get hacerPedido => 'Place order';

  @override
  String quitarUnoDe(String producto) {
    return 'Remove one $producto';
  }

  @override
  String sumarUnoDe(String producto) {
    return 'Add one $producto';
  }

  @override
  String eliminarProducto(String producto) {
    return 'Delete $producto';
  }

  @override
  String get misPedidos => 'My orders';

  @override
  String get cargandoPedidos => 'Loading your orders…';

  @override
  String get sinPedidosTitulo => 'You have no orders yet';

  @override
  String get sinPedidosTexto =>
      'When you place one from the catalog, it will show up here.';

  @override
  String cantidadYFecha(String cantidad, DateTime fecha) {
    final intl.DateFormat fechaDateFormat = intl.DateFormat.MMMd(localeName);
    final String fechaString = fechaDateFormat.format(fecha);

    return '$cantidad · $fechaString';
  }

  @override
  String totalPedido(double monto) {
    final intl.NumberFormat montoNumberFormat = intl.NumberFormat.currency(
      locale: localeName,
      symbol: '\$',
      decimalDigits: 2,
      customPattern: '¤#,##0.00',
    );
    final String montoString = montoNumberFormat.format(monto);

    return 'Total $montoString';
  }

  @override
  String unidadLibra(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad pounds',
      one: '1 pound',
    );
    return '$_temp0';
  }

  @override
  String unidadUnidad(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String unidadCubeta(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad trays',
      one: '1 tray',
    );
    return '$_temp0';
  }

  @override
  String get nombreLibra => 'pound';

  @override
  String get nombreUnidad => 'unit';

  @override
  String get nombreCubeta => 'tray';

  @override
  String get estadoEnviado => 'Sent';

  @override
  String get estadoConfirmado => 'Confirmed';

  @override
  String get estadoRechazado => 'Declined';

  @override
  String get estadoEntregado => 'Delivered';

  @override
  String get explicaEnviado => 'Waiting for the producer to confirm it.';

  @override
  String get explicaConfirmado => 'The producer confirmed your order.';

  @override
  String get explicaRechazado => 'The producer couldn\'t accept your order.';

  @override
  String get explicaEntregado => 'You already received this order.';

  @override
  String estadoParaLector(String estado, String explicacion) {
    return 'Status: $estado. $explicacion';
  }
}
