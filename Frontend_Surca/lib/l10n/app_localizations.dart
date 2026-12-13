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

  /// Nombre de la sección del catálogo en el menú.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get seccionCatalogo;

  /// Nombre de la sección de categorías en el menú.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get seccionCategorias;

  /// Nombre de la sección de pedidos en el menú.
  ///
  /// In es, this message translates to:
  /// **'Pedidos'**
  String get seccionPedidos;

  /// Nombre de la sección del perfil en el menú.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get seccionPerfil;

  /// Aviso al guardar los cambios del perfil.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado'**
  String get perfilActualizado;

  /// Aviso al agregar un producto al carrito.
  ///
  /// In es, this message translates to:
  /// **'{producto} en tu carrito'**
  String enTuCarrito(String producto);

  /// Aviso cuando no quedan unidades para agregar.
  ///
  /// In es, this message translates to:
  /// **'No quedan más unidades de {producto}'**
  String sinMasUnidades(String producto);

  /// Aviso al marcar un favorito.
  ///
  /// In es, this message translates to:
  /// **'{producto} agregado a tus favoritos'**
  String favoritoAgregado(String producto);

  /// Aviso al quitar un favorito.
  ///
  /// In es, this message translates to:
  /// **'{producto} quitado de tus favoritos'**
  String favoritoQuitado(String producto);

  /// Saludo sin nombre, para quien no ha ingresado.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido'**
  String get bienvenido;

  /// Saludo con el primer nombre.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido, {nombre}'**
  String bienvenidoNombre(String nombre);

  /// Frase bajo el saludo.
  ///
  /// In es, this message translates to:
  /// **'Fresco de Loja'**
  String get frescoDeLoja;

  /// Botón para quitar los filtros.
  ///
  /// In es, this message translates to:
  /// **'Ver todos'**
  String get verTodos;

  /// Ayuda del botón que muestra los favoritos.
  ///
  /// In es, this message translates to:
  /// **'Mis favoritos'**
  String get misFavoritos;

  /// Ayuda del botón del carrito.
  ///
  /// In es, this message translates to:
  /// **'Mi carrito'**
  String get miCarrito;

  /// Texto de ejemplo dentro del buscador.
  ///
  /// In es, this message translates to:
  /// **'Buscar papa, queso, frutas…'**
  String get buscarSugerencia;

  /// Ayuda del botón que limpia el buscador.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get borrarBusqueda;

  /// Título de la fila de productores.
  ///
  /// In es, this message translates to:
  /// **'Productores'**
  String get productores;

  /// Botón que abre más categorías.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get filtroMas;

  /// Título de las demás categorías.
  ///
  /// In es, this message translates to:
  /// **'Más categorías'**
  String get masCategorias;

  /// Título de la sección de categorías.
  ///
  /// In es, this message translates to:
  /// **'Explora por categorías'**
  String get exploraCategorias;

  /// Explicación bajo ese título.
  ///
  /// In es, this message translates to:
  /// **'Alimentos frescos, directo de productores de Loja'**
  String get exploraSubtitulo;

  /// Texto de ejemplo del buscador de categorías.
  ///
  /// In es, this message translates to:
  /// **'Buscar dentro de categorías'**
  String get buscarCategorias;

  /// Botón para ver una categoría.
  ///
  /// In es, this message translates to:
  /// **'Explorar'**
  String get explorar;

  /// Descripción corta de cada categoría.
  ///
  /// In es, this message translates to:
  /// **'{nombre, select, hortalizas{Verduras de hoja, coles, zanahorias y más} tuberculos{Papas, yuca, camote y otras raíces} legumbres{Arvejas, habas y fréjol tierno} cereales{Arroz, maíz y granos secos} frutas{Mangos, plátanos y frutas de temporada} hierbas{Cilantro, perejil y plantas aromáticas} lacteos{Queso fresco, quesillo y leche} huevos{Huevos de campo} carnes{Pollo de campo, cerdo y res} cafe{Café y cacao de la zona} dulces{Miel de abeja, panela y dulces} other{Otros productos}}'**
  String descripcionCategoria(String nombre);

  /// Cuántas categorías se ven, con plural.
  ///
  /// In es, this message translates to:
  /// **'Mostrando {cantidad, plural, =1{1 categoría} other{{cantidad} categorías}}'**
  String mostrandoCategorias(int cantidad);

  /// Cuántos productos tiene algo, con plural.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =1{1 producto} other{{cantidad} productos}}'**
  String numeroProductos(int cantidad);

  /// Lectura de un productor y cuántos productos tiene.
  ///
  /// In es, this message translates to:
  /// **'{nombre}, {cantidad, plural, =1{1 producto} other{{cantidad} productos}}'**
  String productorConProductos(String nombre, int cantidad);

  /// Filtro sin categoría.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filtroTodos;

  /// Filtro de favoritos.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get filtroFavoritos;

  /// Estado vacío de favoritos.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos.\nAbre un producto y toca el corazón.'**
  String get sinFavoritos;

  /// Estado vacío de la búsqueda.
  ///
  /// In es, this message translates to:
  /// **'No encontramos productos'**
  String get sinResultados;

  /// Mensaje mientras carga el catálogo.
  ///
  /// In es, this message translates to:
  /// **'Cargando el catálogo…'**
  String get cargandoCatalogo;

  /// Título cuando no hay productos.
  ///
  /// In es, this message translates to:
  /// **'No hay productos todavía'**
  String get catalogoVacioTitulo;

  /// Explicación cuando no hay productos.
  ///
  /// In es, this message translates to:
  /// **'Vuelve pronto: los productores están publicando.'**
  String get catalogoVacioTexto;

  /// Botón para ver todas las categorías.
  ///
  /// In es, this message translates to:
  /// **'Mostrar todo'**
  String get mostrarTodo;

  /// Botón para ver menos categorías.
  ///
  /// In es, this message translates to:
  /// **'Mostrar menos'**
  String get mostrarMenos;

  /// Ayuda del botón de agregar de cada producto.
  ///
  /// In es, this message translates to:
  /// **'Agregar {producto} al carrito'**
  String agregarAlCarrito(String producto);

  /// Nombre de la categoría Hortalizas.
  ///
  /// In es, this message translates to:
  /// **'Hortalizas'**
  String get categoriaHortalizas;

  /// Nombre de la categoría Tubérculos.
  ///
  /// In es, this message translates to:
  /// **'Tubérculos'**
  String get categoriaTuberculos;

  /// Nombre de la categoría Legumbres.
  ///
  /// In es, this message translates to:
  /// **'Legumbres'**
  String get categoriaLegumbres;

  /// Nombre de la categoría Cereales y granos.
  ///
  /// In es, this message translates to:
  /// **'Cereales y granos'**
  String get categoriaCereales;

  /// Nombre de la categoría Frutas.
  ///
  /// In es, this message translates to:
  /// **'Frutas'**
  String get categoriaFrutas;

  /// Nombre de la categoría Hierbas y especias.
  ///
  /// In es, this message translates to:
  /// **'Hierbas y especias'**
  String get categoriaHierbas;

  /// Nombre de la categoría Lácteos.
  ///
  /// In es, this message translates to:
  /// **'Lácteos'**
  String get categoriaLacteos;

  /// Nombre de la categoría Huevos.
  ///
  /// In es, this message translates to:
  /// **'Huevos'**
  String get categoriaHuevos;

  /// Nombre de la categoría Carnes.
  ///
  /// In es, this message translates to:
  /// **'Carnes'**
  String get categoriaCarnes;

  /// Nombre de la categoría Café y cacao.
  ///
  /// In es, this message translates to:
  /// **'Café y cacao'**
  String get categoriaCafe;

  /// Nombre de la categoría Miel y panela.
  ///
  /// In es, this message translates to:
  /// **'Miel y panela'**
  String get categoriaDulces;

  /// Nombre de la categoría Otros.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get categoriaOtros;

  /// Descripción del logotipo para el lector de pantalla.
  ///
  /// In es, this message translates to:
  /// **'Logotipo de Surca'**
  String get logoSurca;

  /// Botón de la cuenta para quien no ha ingresado.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get ingresar;

  /// Aviso cuando un visitante intenta comprar.
  ///
  /// In es, this message translates to:
  /// **'Crea tu cuenta para continuar'**
  String get creaCuentaContinuar;

  /// Ayuda del botón que pasa al modo claro.
  ///
  /// In es, this message translates to:
  /// **'Modo claro'**
  String get modoClaro;

  /// Ayuda del botón que pasa al modo oscuro.
  ///
  /// In es, this message translates to:
  /// **'Modo oscuro'**
  String get modoOscuro;

  /// Tipo de cuenta en el menú de la persona.
  ///
  /// In es, this message translates to:
  /// **'Cuenta de {rol, select, productor{productor} comprador{comprador} admin{administrador} other{{rol}}}'**
  String cuentaDe(String rol);

  /// Ayuda del botón para editar el perfil.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editarPerfil;

  /// Opción del menú de la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Historial de Pedidos'**
  String get historialPedidos;

  /// Opción del menú de la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Mis Productos Favoritos'**
  String get misProductosFavoritos;

  /// Opción y título de los ajustes.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get configuracion;

  /// Opción para salir de la cuenta.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get cerrarSesion;

  /// Unidad en que se vende un producto, junto al precio.
  ///
  /// In es, this message translates to:
  /// **'{unidad, select, libra{libra} kilo{kilo} unidad{unidad} atado{atado} cubeta{cubeta} litro{litro} quintal{quintal} other{{unidad}}}'**
  String unidadDeVenta(String unidad);

  /// Cuántos productos muestra el catálogo con el filtro actual.
  ///
  /// In es, this message translates to:
  /// **'{cantidad, plural, =0{Sin resultados} =1{1 resultado} other{{cantidad} resultados}}'**
  String cantidadResultados(int cantidad);

  /// Título del estado de error.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal'**
  String get algoSalioMal;

  /// Explicación de un error desconocido.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un problema inesperado.'**
  String get problemaInesperado;

  /// Botón para volver a cargar tras un error.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get reintentar;

  /// Botón para volver a cargar cuando no hay nada.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get actualizar;

  /// Título de la pantalla que enseña la letra.
  ///
  /// In es, this message translates to:
  /// **'Muestra tipográfica'**
  String get muestraTipografica;

  /// Frase de ejemplo con tildes, ñ y un monto.
  ///
  /// In es, this message translates to:
  /// **'Fresco de Loja: piña, plátano y café a \$1,50.'**
  String get muestraFrase;

  /// Nombre del peso 400.
  ///
  /// In es, this message translates to:
  /// **'Normal (400)'**
  String get pesoRegular;

  /// Nombre del peso 600.
  ///
  /// In es, this message translates to:
  /// **'Seminegrita (600)'**
  String get pesoSeminegrita;

  /// Nombre del peso 700.
  ///
  /// In es, this message translates to:
  /// **'Negrita (700)'**
  String get pesoNegrita;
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
