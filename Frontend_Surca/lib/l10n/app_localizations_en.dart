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

  @override
  String get seccionEstadisticas => 'Statistics';

  @override
  String get publicarProducto => 'Publish product';

  @override
  String productoPublicado(String producto) {
    return '$producto was published';
  }

  @override
  String productoActualizado(String producto) {
    return '$producto was updated';
  }

  @override
  String productoEliminado(String producto) {
    return '$producto was deleted';
  }

  @override
  String get localGuardado => 'Your business details were saved';

  @override
  String eliminarPregunta(String producto) {
    return 'Delete $producto?';
  }

  @override
  String get eliminarExplicacion =>
      'Buyers will no longer see it in the catalog.';

  @override
  String get cancelar => 'Cancel';

  @override
  String get eliminar => 'Delete';

  @override
  String get eliminarProducto => 'Delete product';

  @override
  String get cargandoMisProductos => 'Loading your products…';

  @override
  String get misProductosVacioTitulo => 'You have not published products yet';

  @override
  String get misProductosVacioTexto =>
      'Tap “Publish product” so buyers can see you.';

  @override
  String get noEncontramosProductos => 'We found no products';

  @override
  String get miCatalogo => 'My catalog';

  @override
  String get buscarEnMiCatalogo => 'Search my catalog…';

  @override
  String get saludoProductor => 'Welcome back!';

  @override
  String saludoProductorNombre(String nombre) {
    return 'Welcome back, $nombre!';
  }

  @override
  String get verPorCategoria => 'View by category';

  @override
  String get filtroTodas => 'All';

  @override
  String get filtrarPorCategoria => 'Filter by category';

  @override
  String get misProductos => 'My products';

  @override
  String get listoParaCrecerTitulo => 'Your catalog is ready to grow!';

  @override
  String get listoParaCrecerTexto =>
      'You have not published products yet. Tap “Publish product” so buyers in Loja can see you.';

  @override
  String editarProductoNombre(String producto) {
    return 'Edit $producto';
  }

  @override
  String masOpcionesDe(String producto) {
    return 'More options for $producto';
  }

  @override
  String porUnidad(String unidad) {
    return ' per $unidad';
  }

  @override
  String porUnidadTitulo(String unidad) {
    return 'Per $unidad';
  }

  @override
  String disponiblesCantidad(int cantidad) {
    return 'Available: $cantidad';
  }

  @override
  String get agotado => 'Sold out';

  @override
  String get errorNombreProducto => 'Enter the product name.';

  @override
  String get errorPrecioCantidad => 'Check the price and quantity.';

  @override
  String get nombreProducto => 'Product name';

  @override
  String get precio => 'Price';

  @override
  String precioPorUnidad(String unidad) {
    return 'Price per $unidad';
  }

  @override
  String get disponibles => 'Available';

  @override
  String get guardarCambios => 'Save changes';

  @override
  String get accesoIniciarSesion => 'Sign in';

  @override
  String get accesoExplorarProductos => 'Explore products';

  @override
  String get accesoRepartidorRegistrate => 'Are you a courier? Sign up';

  @override
  String get accesoLema => 'From the furrow to your table.';

  @override
  String get accesoSublema => 'Producers from Loja, straight to you.';

  @override
  String get accesoSelloCompleto => '100% LOCAL PRODUCE';

  @override
  String get accesoSelloProducto => 'PRODUCE';

  @override
  String get accesoSelloLocal => 'LOCAL';

  @override
  String get accesoSelloLugar => 'LOJA, ECUADOR';

  @override
  String get accesoQuieresRepartir => 'Want to deliver with us?';

  @override
  String get accesoRegistroRepartidor => 'Sign up as a courier';

  @override
  String get accesoSinActivar =>
      'It is not activated yet. Open the link in the email and come back.';

  @override
  String get accesoCorreoReenviado => 'Done, we sent you another email.';

  @override
  String get accesoActivaCuenta => 'Activate your account';

  @override
  String get accesoRevisaCorreo => 'Check your email';

  @override
  String get accesoEnlaceEnviadoA => 'We sent a link to';

  @override
  String get accesoYaActive => 'I already activated my account';

  @override
  String get accesoReenviar => 'Resend the email';

  @override
  String get accesoContrasena => 'Password';

  @override
  String get accesoVerContrasena => 'Show password';

  @override
  String get accesoOcultarContrasena => 'Hide password';

  @override
  String get accesoEscribeCorreo => 'Enter your email';

  @override
  String get accesoAvisoTitulo => 'Your personal data';

  @override
  String get accesoEntendido => 'Got it';

  @override
  String get accesoEntrar => 'Enter';

  @override
  String get accesoCorreoElectronico => 'Email address';

  @override
  String get accesoCorreo => 'Email';

  @override
  String get accesoCorreoEjemplo => 'example@email.com';

  @override
  String get accesoEscribeContrasena => 'Enter your password';

  @override
  String get accesoOlvidasteContrasena => 'Forgot your password?';

  @override
  String get accesoAceptaAviso =>
      'Accept the personal data notice to continue.';

  @override
  String get accesoTuNombre => 'Your name';

  @override
  String get accesoNombre => 'Name';

  @override
  String get accesoEscribeNombre => 'Enter your name';

  @override
  String get accesoMinimoCaracteres => 'At least 8 characters';

  @override
  String get accesoContrasenaCorta =>
      'The password needs at least 8 characters';

  @override
  String get accesoAceptoAviso => 'I accept the personal data notice';

  @override
  String get accesoLeerAviso => 'Read the notice';

  @override
  String get accesoRegistrarme => 'Sign up';

  @override
  String get accesoNotaDemostracion => 'Demo: emails are not sent yet.';

  @override
  String get accesoNotaSpam => 'Also check your spam folder.';

  @override
  String get accesoSolicitudRecibida => 'Request received';

  @override
  String get accesoRecuperarContrasena => 'Recover password';

  @override
  String get accesoEnviando => 'Sending…';

  @override
  String get accesoEnviar => 'Send';

  @override
  String get accesoOContinuaCon => 'or continue with';

  @override
  String get accesoO => 'or';

  @override
  String get accesoGoogleSimulado => 'Continue with Google (simulated)';

  @override
  String get accesoGoogle => 'Continue with Google';

  @override
  String get accesoCreaTuCuenta => 'Create your account';

  @override
  String get accesoComoUsar => 'How will you use Surca?';

  @override
  String get accesoCrearCuenta => 'Create account';

  @override
  String get accesoUnete => 'Join Surca';

  @override
  String get accesoHolaDeNuevo => 'Welcome back';

  @override
  String get accesoSeParte => 'Be part of our community';

  @override
  String get accesoBuenoVerte => 'So good to have you back!';

  @override
  String get accesoRolProductor => 'I sell what I grow or make';

  @override
  String get accesoRolComprador => 'I buy straight from producers in Loja';

  @override
  String get accesoBienvenido => 'Welcome!';

  @override
  String get accesoOExplora => 'or explore without an account';

  @override
  String get accesoEresRepartidor => 'Are you a courier?';

  @override
  String get accesoRegistrateAqui => 'Sign up here';

  @override
  String get accesoYaTienesCuenta => 'Already have an account?';

  @override
  String get accesoSinCuenta => 'Don\'t have an account yet?';

  @override
  String get accesoEntraYSigue => 'Sign in and pick up where you left off.';

  @override
  String get accesoCreaLaTuya =>
      'Create yours and connect with producers from Loja.';

  @override
  String get accesoAbreCorreo =>
      'Open it to activate your account: Surca will continue by itself in a few seconds. If you can\'t find it, check your spam folder.';

  @override
  String get accesoAvisoTexto =>
      'We will use your name, your email and, if you enter them, your phone and area only to manage your account and your orders on Surca. Under Ecuador\'s Personal Data Protection Law you can ask to see, correct or delete them.';

  @override
  String get accesoRecuperarExplicacion =>
      'Enter your email and we will send you the steps to create a new password.';

  @override
  String get accesoConecta =>
      'Connect with the Loja countryside and buy fresh straight from the producer';

  @override
  String accesoReenviarEn(int segundos) {
    return 'Resend in $segundos s';
  }

  @override
  String accesoRecuperarEnviado(String nota) {
    return 'If that email is registered, you will receive the steps to create a new password.\n\n$nota';
  }

  @override
  String get legalTerminos => 'Terms and Conditions';

  @override
  String get legalPrivacidad => 'Privacy Policy';

  @override
  String get legalCookies => 'Cookie Policy';

  @override
  String get legalAceptoInicio => 'I accept the ';

  @override
  String get legalAceptoPrivacidad => 'I accept the ';

  @override
  String get legalAceptaParaContinuar =>
      'Accept the terms and the privacy policy to continue.';

  @override
  String legalVersion(String version, String fecha) {
    return 'Version $version · in effect since $fecha';
  }

  @override
  String get legalAvisoPrueba =>
      'Surca is a UIDE Loja project. This is a test version and the sample data is simulated.';

  @override
  String get legalRevisionPendiente =>
      'Draft to review before publishing the app.';

  @override
  String get cookiesTitulo => 'We use storage in your browser';

  @override
  String get cookiesTexto =>
      'We store what is needed to keep you signed in and remember this choice. We use no advertising or analytics. You can change it whenever you want.';

  @override
  String get cookiesNecesarias => 'Necessary';

  @override
  String get cookiesNecesariasDetalle =>
      'They keep you signed in and remember this choice. Always on.';

  @override
  String get cookiesPreferencias => 'Preferences';

  @override
  String get cookiesPreferenciasDetalle =>
      'They remember your language and dark mode.';

  @override
  String get cookiesAceptarTodas => 'Accept all';

  @override
  String get cookiesSoloNecesarias => 'Only the necessary';

  @override
  String get cookiesPersonalizar => 'Customize';

  @override
  String get cookiesGuardar => 'Save my choice';

  @override
  String get cookiesMasInformacion => 'More information';

  @override
  String get cookiesPreferenciasMenu => 'Cookie preferences';
}
