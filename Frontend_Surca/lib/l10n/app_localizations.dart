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

  /// Sección de estadísticas en el menú del productor.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get seccionEstadisticas;

  /// Botón para publicar un producto nuevo.
  ///
  /// In es, this message translates to:
  /// **'Publicar producto'**
  String get publicarProducto;

  /// Aviso al publicar un producto.
  ///
  /// In es, this message translates to:
  /// **'{producto} se publicó'**
  String productoPublicado(String producto);

  /// Aviso al guardar los cambios de un producto.
  ///
  /// In es, this message translates to:
  /// **'{producto} se actualizó'**
  String productoActualizado(String producto);

  /// Aviso al eliminar un producto.
  ///
  /// In es, this message translates to:
  /// **'{producto} se eliminó'**
  String productoEliminado(String producto);

  /// Aviso al guardar los datos del local.
  ///
  /// In es, this message translates to:
  /// **'Datos de tu local guardados'**
  String get localGuardado;

  /// Título del diálogo para eliminar un producto.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar {producto}?'**
  String eliminarPregunta(String producto);

  /// Explicación del diálogo para eliminar.
  ///
  /// In es, this message translates to:
  /// **'Los compradores dejarán de verlo en el catálogo.'**
  String get eliminarExplicacion;

  /// Botón para cerrar un diálogo sin hacer nada.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelar;

  /// Botón que confirma la eliminación.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get eliminar;

  /// Opción del menú de un producto.
  ///
  /// In es, this message translates to:
  /// **'Eliminar producto'**
  String get eliminarProducto;

  /// Texto mientras cargan los productos del productor.
  ///
  /// In es, this message translates to:
  /// **'Cargando tus productos…'**
  String get cargandoMisProductos;

  /// Título cuando el productor no tiene productos.
  ///
  /// In es, this message translates to:
  /// **'Aún no publicas productos'**
  String get misProductosVacioTitulo;

  /// Texto cuando el productor no tiene productos.
  ///
  /// In es, this message translates to:
  /// **'Toca «Publicar producto» para que los compradores te vean.'**
  String get misProductosVacioTexto;

  /// La búsqueda del productor no dio resultados.
  ///
  /// In es, this message translates to:
  /// **'No encontramos productos'**
  String get noEncontramosProductos;

  /// Título de la pantalla de productos del productor.
  ///
  /// In es, this message translates to:
  /// **'Mi catálogo'**
  String get miCatalogo;

  /// Sugerencia del buscador del productor.
  ///
  /// In es, this message translates to:
  /// **'Buscar en mi catálogo…'**
  String get buscarEnMiCatalogo;

  /// Saludo al productor sin nombre.
  ///
  /// In es, this message translates to:
  /// **'¡Hola de nuevo!'**
  String get saludoProductor;

  /// Saludo al productor con su nombre.
  ///
  /// In es, this message translates to:
  /// **'¡Hola de nuevo, {nombre}!'**
  String saludoProductorNombre(String nombre);

  /// Título de la hoja de filtros.
  ///
  /// In es, this message translates to:
  /// **'Ver por categoría'**
  String get verPorCategoria;

  /// Opción que muestra todas las categorías.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filtroTodas;

  /// Ayuda del botón de filtro.
  ///
  /// In es, this message translates to:
  /// **'Filtrar por categoría'**
  String get filtrarPorCategoria;

  /// Encabezado de la cuadrícula del productor.
  ///
  /// In es, this message translates to:
  /// **'Mis productos'**
  String get misProductos;

  /// Título que invita a publicar el primer producto.
  ///
  /// In es, this message translates to:
  /// **'¡Tu catálogo está listo para crecer!'**
  String get listoParaCrecerTitulo;

  /// Texto que invita a publicar el primer producto.
  ///
  /// In es, this message translates to:
  /// **'Aún no publicas productos. Toca «Publicar producto» para que los compradores de Loja te vean.'**
  String get listoParaCrecerTexto;

  /// Ayuda del lápiz y título de la hoja para editar.
  ///
  /// In es, this message translates to:
  /// **'Editar {producto}'**
  String editarProductoNombre(String producto);

  /// Ayuda del botón de tres puntos.
  ///
  /// In es, this message translates to:
  /// **'Más opciones de {producto}'**
  String masOpcionesDe(String producto);

  /// Va después del precio, con un espacio delante.
  ///
  /// In es, this message translates to:
  /// **' por {unidad}'**
  String porUnidad(String unidad);

  /// Subtítulo de cada presentación al editar.
  ///
  /// In es, this message translates to:
  /// **'Por {unidad}'**
  String porUnidadTitulo(String unidad);

  /// Unidades que quedan de un producto.
  ///
  /// In es, this message translates to:
  /// **'Disponibles: {cantidad}'**
  String disponiblesCantidad(int cantidad);

  /// El producto no tiene unidades.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get agotado;

  /// Error al guardar sin nombre.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del producto.'**
  String get errorNombreProducto;

  /// Error de precio o cantidad al guardar.
  ///
  /// In es, this message translates to:
  /// **'Revisa el precio y la cantidad.'**
  String get errorPrecioCantidad;

  /// Etiqueta del campo del nombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre del producto'**
  String get nombreProducto;

  /// Etiqueta del campo del precio.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get precio;

  /// Etiqueta del precio con su unidad.
  ///
  /// In es, this message translates to:
  /// **'Precio por {unidad}'**
  String precioPorUnidad(String unidad);

  /// Etiqueta del campo de cantidad disponible.
  ///
  /// In es, this message translates to:
  /// **'Disponibles'**
  String get disponibles;

  /// Botón que guarda el producto editado.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get guardarCambios;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get accesoIniciarSesion;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Explorar productos'**
  String get accesoExplorarProductos;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¿Eres repartidor? Regístrate'**
  String get accesoRepartidorRegistrate;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Del surco a tu mesa.'**
  String get accesoLema;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Productores de Loja, directo contigo.'**
  String get accesoSublema;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'100% PRODUCTO LOCAL'**
  String get accesoSelloCompleto;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'PRODUCTO'**
  String get accesoSelloProducto;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'LOCAL'**
  String get accesoSelloLocal;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'LOJA, ECUADOR'**
  String get accesoSelloLugar;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres repartir con nosotros?'**
  String get accesoQuieresRepartir;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Regístrate como repartidor'**
  String get accesoRegistroRepartidor;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Todavía no está activada. Abre el enlace del correo y vuelve aquí.'**
  String get accesoSinActivar;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Listo, te enviamos otro correo.'**
  String get accesoCorreoReenviado;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Activa tu cuenta'**
  String get accesoActivaCuenta;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu correo electrónico'**
  String get accesoRevisaCorreo;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos un enlace a'**
  String get accesoEnlaceEnviadoA;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Ya activé mi cuenta'**
  String get accesoYaActive;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Reenviar el correo'**
  String get accesoReenviar;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get accesoContrasena;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Ver contraseña'**
  String get accesoVerContrasena;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get accesoOcultarContrasena;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo'**
  String get accesoEscribeCorreo;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Tus datos personales'**
  String get accesoAvisoTitulo;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get accesoEntendido;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get accesoEntrar;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get accesoCorreoElectronico;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get accesoCorreo;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'ejemplo@correo.com'**
  String get accesoCorreoEjemplo;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu contraseña'**
  String get accesoEscribeContrasena;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get accesoOlvidasteContrasena;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Acepta el aviso de datos personales para continuar.'**
  String get accesoAceptaAviso;

  /// No description provided for @accesoTuNombre.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get accesoTuNombre;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get accesoNombre;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu nombre'**
  String get accesoEscribeNombre;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres'**
  String get accesoMinimoCaracteres;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'La contraseña necesita al menos 8 caracteres'**
  String get accesoContrasenaCorta;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Acepto el aviso de datos personales'**
  String get accesoAceptoAviso;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Leer el aviso'**
  String get accesoLeerAviso;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Registrarme'**
  String get accesoRegistrarme;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Demostración: todavía no se envían correos.'**
  String get accesoNotaDemostracion;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Revisa también la carpeta de correo no deseado.'**
  String get accesoNotaSpam;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Solicitud recibida'**
  String get accesoSolicitudRecibida;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Recuperar contraseña'**
  String get accesoRecuperarContrasena;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Enviando…'**
  String get accesoEnviando;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get accesoEnviar;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'o continúa con'**
  String get accesoOContinuaCon;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'o'**
  String get accesoO;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google (simulado)'**
  String get accesoGoogleSimulado;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get accesoGoogle;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Crea tu cuenta'**
  String get accesoCreaTuCuenta;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo vas a usar Surca?'**
  String get accesoComoUsar;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get accesoCrearCuenta;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Únete a Surca'**
  String get accesoUnete;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Hola de nuevo'**
  String get accesoHolaDeNuevo;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Sé parte de nuestra comunidad'**
  String get accesoSeParte;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¡Qué bueno tenerte de vuelta!'**
  String get accesoBuenoVerte;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Vendo lo que cultivo o produzco'**
  String get accesoRolProductor;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Compro directo a productores de Loja'**
  String get accesoRolComprador;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido!'**
  String get accesoBienvenido;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'o explora sin cuenta'**
  String get accesoOExplora;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¿Eres repartidor?'**
  String get accesoEresRepartidor;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Regístrate aquí'**
  String get accesoRegistrateAqui;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get accesoYaTienesCuenta;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'¿Aún no tienes cuenta?'**
  String get accesoSinCuenta;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Entra y sigue donde lo dejaste.'**
  String get accesoEntraYSigue;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Crea la tuya y conéctate con los productores de Loja.'**
  String get accesoCreaLaTuya;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Ábrelo para activar tu cuenta: Surca entra sola en unos segundos. Si no lo encuentras, revisa la carpeta de spam.'**
  String get accesoAbreCorreo;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Usaremos tu nombre, tu correo y, si los escribes, tu teléfono y tu sector solo para manejar tu cuenta y tus pedidos en Surca. Según la Ley de Protección de Datos Personales puedes pedir verlos, corregirlos o eliminarlos.'**
  String get accesoAvisoTexto;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo y te enviaremos los pasos para crear una contraseña nueva.'**
  String get accesoRecuperarExplicacion;

  /// Texto de bienvenida, ingreso o registro.
  ///
  /// In es, this message translates to:
  /// **'Conecta con el campo lojano y compra fresco directo del productor'**
  String get accesoConecta;

  /// Botón mientras se espera para reenviar el correo.
  ///
  /// In es, this message translates to:
  /// **'Reenviar en {segundos} s'**
  String accesoReenviarEn(int segundos);

  /// Mensaje al pedir una contraseña nueva.
  ///
  /// In es, this message translates to:
  /// **'Si ese correo está registrado, recibirás los pasos para crear una contraseña nueva.\n\n{nota}'**
  String accesoRecuperarEnviado(String nota);

  /// Nombre del documento de términos.
  ///
  /// In es, this message translates to:
  /// **'Términos y condiciones'**
  String get legalTerminos;

  /// Nombre del documento de privacidad.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get legalPrivacidad;

  /// Nombre del documento de cookies.
  ///
  /// In es, this message translates to:
  /// **'Política de cookies'**
  String get legalCookies;

  /// Primera parte de la frase de aceptación, antes del enlace a los términos.
  ///
  /// In es, this message translates to:
  /// **'Acepto los '**
  String get legalAceptoInicio;

  /// Frase de aceptación, antes del enlace a la política de privacidad.
  ///
  /// In es, this message translates to:
  /// **'Acepto la '**
  String get legalAceptoPrivacidad;

  /// Aviso cuando falta marcar la casilla de aceptación.
  ///
  /// In es, this message translates to:
  /// **'Acepta los términos y la política de privacidad para continuar.'**
  String get legalAceptaParaContinuar;

  /// Versión y fecha de los documentos legales.
  ///
  /// In es, this message translates to:
  /// **'Versión {version} · vigente desde {fecha}'**
  String legalVersion(String version, String fecha);

  /// Nota al inicio de los documentos legales.
  ///
  /// In es, this message translates to:
  /// **'Surca es un proyecto de la UIDE Loja. Esta es una versión de prueba y los datos de ejemplo son simulados.'**
  String get legalAvisoPrueba;

  /// Nota de que los textos legales aún no son definitivos.
  ///
  /// In es, this message translates to:
  /// **'Borrador por revisar antes de publicar la app.'**
  String get legalRevisionPendiente;

  /// Título del aviso de cookies.
  ///
  /// In es, this message translates to:
  /// **'Usamos almacenamiento en tu navegador'**
  String get cookiesTitulo;

  /// Texto del aviso de cookies.
  ///
  /// In es, this message translates to:
  /// **'Guardamos lo necesario para mantener tu sesión y recordar esta elección. No usamos publicidad ni analítica. Puedes cambiarla cuando quieras.'**
  String get cookiesTexto;

  /// Tipo de cookies que siempre están activas.
  ///
  /// In es, this message translates to:
  /// **'Necesarias'**
  String get cookiesNecesarias;

  /// Explica las cookies necesarias.
  ///
  /// In es, this message translates to:
  /// **'Mantienen tu sesión y recuerdan esta elección. Siempre activas.'**
  String get cookiesNecesariasDetalle;

  /// Tipo de cookies opcionales.
  ///
  /// In es, this message translates to:
  /// **'Preferencias'**
  String get cookiesPreferencias;

  /// Explica las cookies de preferencias.
  ///
  /// In es, this message translates to:
  /// **'Recuerdan tu idioma y el modo oscuro.'**
  String get cookiesPreferenciasDetalle;

  /// Botón del aviso de cookies.
  ///
  /// In es, this message translates to:
  /// **'Aceptar todas'**
  String get cookiesAceptarTodas;

  /// Botón del aviso de cookies.
  ///
  /// In es, this message translates to:
  /// **'Solo las necesarias'**
  String get cookiesSoloNecesarias;

  /// Botón que abre las opciones de cookies.
  ///
  /// In es, this message translates to:
  /// **'Personalizar'**
  String get cookiesPersonalizar;

  /// Botón que guarda las cookies elegidas.
  ///
  /// In es, this message translates to:
  /// **'Guardar mi elección'**
  String get cookiesGuardar;

  /// Enlace a la política de cookies.
  ///
  /// In es, this message translates to:
  /// **'Más información'**
  String get cookiesMasInformacion;

  /// Opción para cambiar la elección de cookies.
  ///
  /// In es, this message translates to:
  /// **'Preferencias de cookies'**
  String get cookiesPreferenciasMenu;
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
