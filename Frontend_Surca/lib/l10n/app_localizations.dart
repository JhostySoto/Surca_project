import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('en'),
  ];

  /// No description provided for @seccionCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get seccionCatalogo;

  /// No description provided for @seccionCategorias.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get seccionCategorias;

  /// No description provided for @seccionPedidos.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get seccionPedidos;

  /// No description provided for @seccionPerfil.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get seccionPerfil;

  /// No description provided for @perfilActualizado.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado'**
  String get perfilActualizado;

  /// No description provided for @enTuCarrito.
  ///
  /// In es, this message translates to:
  /// **'{producto} en tu carrito'**
  String enTuCarrito(String producto);

  /// No description provided for @sinMasUnidades.
  ///
  /// In es, this message translates to:
  /// **'No quedan más unidades de {producto}'**
  String sinMasUnidades(String producto);

  /// No description provided for @favoritoAgregado.
  ///
  /// In es, this message translates to:
  /// **'{producto} agregado a tus favoritos'**
  String favoritoAgregado(String producto);

  /// No description provided for @favoritoQuitado.
  ///
  /// In es, this message translates to:
  /// **'{producto} quitado de tus favoritos'**
  String favoritoQuitado(String producto);

  /// No description provided for @bienvenido.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido'**
  String get bienvenido;

  /// No description provided for @bienvenidoNombre.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido, {nombre}'**
  String bienvenidoNombre(String nombre);

  /// No description provided for @frescoDeLoja.
  ///
  /// In es, this message translates to:
  /// **'Fresco de Loja'**
  String get frescoDeLoja;

  /// No description provided for @verTodos.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get verTodos;

  /// No description provided for @misFavoritos.
  ///
  /// In es, this message translates to:
  /// **'Mis favoritos'**
  String get misFavoritos;

  /// No description provided for @miCarrito.
  ///
  /// In es, this message translates to:
  /// **'Mi carrito'**
  String get miCarrito;

  /// No description provided for @buscarSugerencia.
  ///
  /// In es, this message translates to:
  /// **'Buscar papa, queso, frutas…'**
  String get buscarSugerencia;

  /// No description provided for @borrarBusqueda.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get borrarBusqueda;

  /// No description provided for @productores.
  ///
  /// In es, this message translates to:
  /// **'Productores'**
  String get productores;

  /// No description provided for @filtroMas.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get filtroMas;

  /// No description provided for @masCategorias.
  ///
  /// In es, this message translates to:
  /// **'Más categorías'**
  String get masCategorias;

  /// No description provided for @exploraCategorias.
  ///
  /// In es, this message translates to:
  /// **'Explora por categorías'**
  String get exploraCategorias;

  /// No description provided for @exploraSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Alimentos frescos, directo de productores de Loja'**
  String get exploraSubtitulo;

  /// No description provided for @buscarCategorias.
  ///
  /// In es, this message translates to:
  /// **'Buscar dentro de categorías'**
  String get buscarCategorias;

  /// No description provided for @explorar.
  ///
  /// In es, this message translates to:
  /// **'Explorar'**
  String get explorar;

  /// No description provided for @descripcionCategoria.
  ///
  /// In es, this message translates to:
  /// **'{nombre, select, hortalizas{Verduras de hoja, coles, zanahorias y más} tuberculos{Papas, yuca, camote y otras raíces} legumbres{Arvejas, habas y fréjol tierno} cereales{Arroz, maíz y granos secos} frutas{Mangos, plátanos y frutas de temporada} hierbas{Cilantro, perejil y plantas aromáticas} lacteos{Queso fresco, quesillo y leche} huevos{Huevos de campo} carnes{Pollo de campo, cerdo y res} cafe{Café y cacao de la zona} dulces{Miel de abeja, panela y dulces} other{Otros productos}}'**
  String descripcionCategoria(String nombre);

  /// No description provided for @mostrandoCategorias.
  ///
  /// In es, this message translates to:
  /// **'Mostrando {cantidad, plural, =1{1 categoría} other{{cantidad} categorías}}'**
  String mostrandoCategorias(int cantidad);

  /// No description provided for @numeroProductos.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =1{1 producto} other{{cantidad} productos}}'**
  String numeroProductos(int cantidad);

  /// No description provided for @productorConProductos.
  ///
  /// In es, this message translates to:
  /// **'{nombre}, {cantidad, plural, =1{1 producto} other{{cantidad} productos}}'**
  String productorConProductos(String nombre, int cantidad);

  /// No description provided for @filtroTodos.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filtroTodos;

  /// No description provided for @filtroFavoritos.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get filtroFavoritos;

  /// No description provided for @sinFavoritos.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos.\nAbre un producto y toca el corazón.'**
  String get sinFavoritos;

  /// No description provided for @sinResultados.
  ///
  /// In es, this message translates to:
  /// **'No encontramos productos'**
  String get sinResultados;

  /// No description provided for @cargandoCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Cargando el catálogo…'**
  String get cargandoCatalogo;

  /// No description provided for @catalogoVacioTitulo.
  ///
  /// In es, this message translates to:
  /// **'No hay productos todavía'**
  String get catalogoVacioTitulo;

  /// No description provided for @catalogoVacioTexto.
  ///
  /// In es, this message translates to:
  /// **'Vuelve pronto: los productores están publicando.'**
  String get catalogoVacioTexto;

  /// No description provided for @mostrarTodo.
  ///
  /// In es, this message translates to:
  /// **'Mostrar todo'**
  String get mostrarTodo;

  /// No description provided for @mostrarMenos.
  ///
  /// In es, this message translates to:
  /// **'Mostrar menos'**
  String get mostrarMenos;

  /// No description provided for @agregarAlCarrito.
  ///
  /// In es, this message translates to:
  /// **'Agregar {producto} al carrito'**
  String agregarAlCarrito(String producto);

  /// No description provided for @categoriaHortalizas.
  ///
  /// In es, this message translates to:
  /// **'Hortalizas'**
  String get categoriaHortalizas;

  /// No description provided for @categoriaTuberculos.
  ///
  /// In es, this message translates to:
  /// **'Tubérculos'**
  String get categoriaTuberculos;

  /// No description provided for @categoriaLegumbres.
  ///
  /// In es, this message translates to:
  /// **'Legumbres'**
  String get categoriaLegumbres;

  /// No description provided for @categoriaCereales.
  ///
  /// In es, this message translates to:
  /// **'Cereales y granos'**
  String get categoriaCereales;

  /// No description provided for @categoriaFrutas.
  ///
  /// In es, this message translates to:
  /// **'Frutas'**
  String get categoriaFrutas;

  /// No description provided for @categoriaHierbas.
  ///
  /// In es, this message translates to:
  /// **'Hierbas y especias'**
  String get categoriaHierbas;

  /// No description provided for @categoriaLacteos.
  ///
  /// In es, this message translates to:
  /// **'Lácteos'**
  String get categoriaLacteos;

  /// No description provided for @categoriaHuevos.
  ///
  /// In es, this message translates to:
  /// **'Huevos'**
  String get categoriaHuevos;

  /// No description provided for @categoriaCarnes.
  ///
  /// In es, this message translates to:
  /// **'Carnes'**
  String get categoriaCarnes;

  /// No description provided for @categoriaCafe.
  ///
  /// In es, this message translates to:
  /// **'Café y cacao'**
  String get categoriaCafe;

  /// No description provided for @categoriaDulces.
  ///
  /// In es, this message translates to:
  /// **'Miel y panela'**
  String get categoriaDulces;

  /// No description provided for @categoriaOtros.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get categoriaOtros;

  /// Título del carrito cuando no tiene productos.
  ///
  /// In es, this message translates to:
  /// **'Carrito vacío'**
  String get carritoVacio;

  /// Botón del carrito vacío que vuelve al catálogo.
  ///
  /// In es, this message translates to:
  /// **'Ir al catálogo'**
  String get irAlCatalogo;

  /// Cuántos productos distintos hay en el carrito; se usa en el resumen y al confirmar.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =0{Sin productos} =1{1 producto} other{{cantidad} productos}}'**
  String carritoProductos(int cantidad);

  /// Aviso arriba del carrito cuando los productos son de varios productores.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =1{Tu compra es a 1 productor.} other{Tu compra es a {cantidad} productores. Cada uno confirma su parte.}}'**
  String avisoVariosProductores(int cantidad);

  /// Suma de los productos de un productor, en dólares.
  ///
  /// In es, this message translates to:
  /// **'Subtotal: {monto}'**
  String subtotalMonto(double monto);

  /// Total a pagar, en dólares.
  ///
  /// In es, this message translates to:
  /// **'Total: {monto}'**
  String totalMonto(double monto);

  /// Precio de un producto y su unidad de venta, por ejemplo $1,25 por libra.
  ///
  /// In es, this message translates to:
  /// **'{precio} por {unidad}'**
  String precioPorUnidad(double precio, String unidad);

  /// Botón que envía el carrito.
  ///
  /// In es, this message translates to:
  /// **'Hacer pedido'**
  String get hacerPedido;

  /// Ayuda del botón menos en una línea del carrito.
  ///
  /// In es, this message translates to:
  /// **'Quitar uno de {producto}'**
  String quitarUnoDe(String producto);

  /// Ayuda del botón más en una línea del carrito.
  ///
  /// In es, this message translates to:
  /// **'Sumar uno de {producto}'**
  String sumarUnoDe(String producto);

  /// Ayuda del botón que saca el producto del carrito.
  ///
  /// In es, this message translates to:
  /// **'Eliminar {producto}'**
  String eliminarProducto(String producto);

  /// Título de la pantalla con el historial de pedidos del comprador.
  ///
  /// In es, this message translates to:
  /// **'Mis pedidos'**
  String get misPedidos;

  /// Texto mientras llegan los pedidos.
  ///
  /// In es, this message translates to:
  /// **'Cargando tus pedidos…'**
  String get cargandoPedidos;

  /// Título cuando el comprador no tiene pedidos.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes pedidos'**
  String get sinPedidosTitulo;

  /// Explicación cuando el comprador no tiene pedidos.
  ///
  /// In es, this message translates to:
  /// **'Cuando hagas uno desde el catálogo, aparecerá aquí.'**
  String get sinPedidosTexto;

  /// Cantidad pedida con su unidad y el día del pedido, por ejemplo 5 libras · 9 dic.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} · {fecha}'**
  String cantidadYFecha(String cantidad, DateTime fecha);

  /// Total de un pedido en la lista de pedidos.
  ///
  /// In es, this message translates to:
  /// **'Total {monto}'**
  String totalPedido(double monto);

  /// Cantidad vendida por libra.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =1{1 libra} other{{cantidad} libras}}'**
  String unidadLibra(int cantidad);

  /// Cantidad vendida por unidad.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =1{1 unidad} other{{cantidad} unidades}}'**
  String unidadUnidad(int cantidad);

  /// Cantidad vendida por cubeta (de huevos).
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =1{1 cubeta} other{{cantidad} cubetas}}'**
  String unidadCubeta(int cantidad);

  /// Unidad de venta en singular, junto al precio.
  ///
  /// In es, this message translates to:
  /// **'libra'**
  String get nombreLibra;

  /// Unidad de venta en singular, junto al precio.
  ///
  /// In es, this message translates to:
  /// **'unidad'**
  String get nombreUnidad;

  /// Unidad de venta en singular, junto al precio (huevos).
  ///
  /// In es, this message translates to:
  /// **'cubeta'**
  String get nombreCubeta;

  /// Paso del pedido: el comprador lo envió.
  ///
  /// In es, this message translates to:
  /// **'Enviado'**
  String get estadoEnviado;

  /// Paso del pedido: el productor lo aceptó.
  ///
  /// In es, this message translates to:
  /// **'Confirmado'**
  String get estadoConfirmado;

  /// Paso del pedido: el productor no lo aceptó.
  ///
  /// In es, this message translates to:
  /// **'Rechazado'**
  String get estadoRechazado;

  /// Paso del pedido: el comprador lo recibió.
  ///
  /// In es, this message translates to:
  /// **'Entregado'**
  String get estadoEntregado;

  /// Frase bajo los pasos de un pedido enviado.
  ///
  /// In es, this message translates to:
  /// **'Esperando que el productor lo confirme.'**
  String get explicaEnviado;

  /// Frase bajo los pasos de un pedido confirmado.
  ///
  /// In es, this message translates to:
  /// **'El productor confirmó tu pedido.'**
  String get explicaConfirmado;

  /// Frase bajo los pasos de un pedido rechazado.
  ///
  /// In es, this message translates to:
  /// **'El productor no pudo aceptar tu pedido.'**
  String get explicaRechazado;

  /// Frase bajo los pasos de un pedido entregado.
  ///
  /// In es, this message translates to:
  /// **'Ya recibiste este pedido.'**
  String get explicaEntregado;

  /// Lo que lee TalkBack sobre el avance de un pedido.
  ///
  /// In es, this message translates to:
  /// **'Estado: {estado}. {explicacion}'**
  String estadoParaLector(String estado, String explicacion);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
