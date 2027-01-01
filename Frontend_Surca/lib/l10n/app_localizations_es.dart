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
  String get filtroMas => 'Más';

  @override
  String get masCategorias => 'Más categorías';

  @override
  String get exploraCategorias => 'Explora por categorías';

  @override
  String get exploraSubtitulo =>
      'Alimentos frescos, directo de productores de Loja';

  @override
  String get buscarCategorias => 'Buscar dentro de categorías';

  @override
  String get explorar => 'Explorar';

  @override
  String descripcionCategoria(String nombre) {
    String _temp0 = intl.Intl.selectLogic(nombre, {
      'hortalizas': 'Verduras de hoja, coles, zanahorias y más',
      'tuberculos': 'Papas, yuca, camote y otras raíces',
      'legumbres': 'Arvejas, habas y fréjol tierno',
      'cereales': 'Arroz, maíz y granos secos',
      'frutas': 'Mangos, plátanos y frutas de temporada',
      'hierbas': 'Cilantro, perejil y plantas aromáticas',
      'lacteos': 'Queso fresco, quesillo y leche',
      'huevos': 'Huevos de campo',
      'carnes': 'Pollo de campo, cerdo y res',
      'cafe': 'Café y cacao de la zona',
      'dulces': 'Miel de abeja, panela y dulces',
      'other': 'Otros productos',
    });
    return '$_temp0';
  }

  @override
  String mostrandoCategorias(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad categorías',
      one: '1 categoría',
    );
    return 'Mostrando $_temp0';
  }

  @override
  String numeroProductos(int cantidad) {
    String _temp0 = intl.Intl.pluralLogic(
      cantidad,
      locale: localeName,
      other: '$cantidad productos',
      one: '1 producto',
    );
    return '$_temp0';
  }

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

  @override
  String get logoSurca => 'Logotipo de Surca';

  @override
  String get ingresar => 'Ingresar';

  @override
  String get creaCuentaContinuar => 'Crea tu cuenta para continuar';

  @override
  String get modoClaro => 'Modo claro';

  @override
  String get modoOscuro => 'Modo oscuro';

  @override
  String cuentaDe(String rol) {
    String _temp0 = intl.Intl.selectLogic(rol, {
      'productor': 'productor',
      'comprador': 'comprador',
      'admin': 'administrador',
      'other': '$rol',
    });
    return 'Cuenta de $_temp0';
  }

  @override
  String get editarPerfil => 'Editar perfil';

  @override
  String get historialPedidos => 'Historial de Pedidos';

  @override
  String get misProductosFavoritos => 'Mis Productos Favoritos';

  @override
  String get configuracion => 'Configuración';

  @override
  String get cerrarSesion => 'Cerrar sesión';

  @override
  String unidadDeVenta(String unidad) {
    String _temp0 = intl.Intl.selectLogic(unidad, {
      'libra': 'libra',
      'kilo': 'kilo',
      'unidad': 'unidad',
      'atado': 'atado',
      'cubeta': 'cubeta',
      'litro': 'litro',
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
      other: '$cantidad resultados',
      one: '1 resultado',
      zero: 'Sin resultados',
    );
    return '$_temp0';
  }

  @override
  String get algoSalioMal => 'Algo salió mal';

  @override
  String get problemaInesperado => 'Ocurrió un problema inesperado.';

  @override
  String get reintentar => 'Reintentar';

  @override
  String get actualizar => 'Actualizar';

  @override
  String get muestraTipografica => 'Muestra tipográfica';

  @override
  String get muestraFrase => 'Fresco de Loja: piña, plátano y café a \$1,50.';

  @override
  String get pesoRegular => 'Normal (400)';

  @override
  String get pesoSeminegrita => 'Seminegrita (600)';

  @override
  String get pesoNegrita => 'Negrita (700)';

  @override
  String get seccionEstadisticas => 'Estadísticas';

  @override
  String get publicarProducto => 'Publicar producto';

  @override
  String productoPublicado(String producto) {
    return '$producto se publicó';
  }

  @override
  String productoActualizado(String producto) {
    return '$producto se actualizó';
  }

  @override
  String productoEliminado(String producto) {
    return '$producto se eliminó';
  }

  @override
  String get localGuardado => 'Datos de tu local guardados';

  @override
  String eliminarPregunta(String producto) {
    return '¿Eliminar $producto?';
  }

  @override
  String get eliminarExplicacion =>
      'Los compradores dejarán de verlo en el catálogo.';

  @override
  String get cancelar => 'Cancelar';

  @override
  String get eliminar => 'Eliminar';

  @override
  String get eliminarProducto => 'Eliminar producto';

  @override
  String get cargandoMisProductos => 'Cargando tus productos…';

  @override
  String get misProductosVacioTitulo => 'Aún no publicas productos';

  @override
  String get misProductosVacioTexto =>
      'Toca «Publicar producto» para que los compradores te vean.';

  @override
  String get noEncontramosProductos => 'No encontramos productos';

  @override
  String get miCatalogo => 'Mi catálogo';

  @override
  String get buscarEnMiCatalogo => 'Buscar en mi catálogo…';

  @override
  String get saludoProductor => '¡Hola de nuevo!';

  @override
  String saludoProductorNombre(String nombre) {
    return '¡Hola de nuevo, $nombre!';
  }

  @override
  String get verPorCategoria => 'Ver por categoría';

  @override
  String get filtroTodas => 'Todas';

  @override
  String get filtrarPorCategoria => 'Filtrar por categoría';

  @override
  String get misProductos => 'Mis productos';

  @override
  String get listoParaCrecerTitulo => '¡Tu catálogo está listo para crecer!';

  @override
  String get listoParaCrecerTexto =>
      'Aún no publicas productos. Toca «Publicar producto» para que los compradores de Loja te vean.';

  @override
  String editarProductoNombre(String producto) {
    return 'Editar $producto';
  }

  @override
  String masOpcionesDe(String producto) {
    return 'Más opciones de $producto';
  }

  @override
  String porUnidad(String unidad) {
    return ' por $unidad';
  }

  @override
  String porUnidadTitulo(String unidad) {
    return 'Por $unidad';
  }

  @override
  String disponiblesCantidad(int cantidad) {
    return 'Disponibles: $cantidad';
  }

  @override
  String get agotado => 'Agotado';

  @override
  String get errorNombreProducto => 'Escribe el nombre del producto.';

  @override
  String get errorPrecioCantidad => 'Revisa el precio y la cantidad.';

  @override
  String get nombreProducto => 'Nombre del producto';

  @override
  String get precio => 'Precio';

  @override
  String precioPorUnidad(String unidad) {
    return 'Precio por $unidad';
  }

  @override
  String get disponibles => 'Disponibles';

  @override
  String get guardarCambios => 'Guardar cambios';

  @override
  String get accesoIniciarSesion => 'Iniciar sesión';

  @override
  String get accesoExplorarProductos => 'Explorar productos';

  @override
  String get accesoRepartidorRegistrate => '¿Eres repartidor? Regístrate';

  @override
  String get accesoLema => 'Del surco a tu mesa.';

  @override
  String get accesoSublema => 'Productores de Loja, directo contigo.';

  @override
  String get accesoSelloCompleto => '100% PRODUCTO LOCAL';

  @override
  String get accesoSelloProducto => 'PRODUCTO';

  @override
  String get accesoSelloLocal => 'LOCAL';

  @override
  String get accesoSelloLugar => 'LOJA, ECUADOR';

  @override
  String get accesoQuieresRepartir => '¿Quieres repartir con nosotros?';

  @override
  String get accesoRegistroRepartidor => 'Regístrate como repartidor';

  @override
  String get accesoSinActivar =>
      'Todavía no está activada. Abre el enlace del correo y vuelve aquí.';

  @override
  String get accesoCorreoReenviado => 'Listo, te enviamos otro correo.';

  @override
  String get accesoActivaCuenta => 'Activa tu cuenta';

  @override
  String get accesoRevisaCorreo => 'Revisa tu correo electrónico';

  @override
  String get accesoEnlaceEnviadoA => 'Te enviamos un enlace a';

  @override
  String get accesoYaActive => 'Ya activé mi cuenta';

  @override
  String get accesoReenviar => 'Reenviar el correo';

  @override
  String get accesoContrasena => 'Contraseña';

  @override
  String get accesoVerContrasena => 'Ver contraseña';

  @override
  String get accesoOcultarContrasena => 'Ocultar contraseña';

  @override
  String get accesoEscribeCorreo => 'Escribe tu correo';

  @override
  String get accesoAvisoTitulo => 'Tus datos personales';

  @override
  String get accesoEntendido => 'Entendido';

  @override
  String get accesoEntrar => 'Entrar';

  @override
  String get accesoCorreoElectronico => 'Correo electrónico';

  @override
  String get accesoCorreo => 'Correo';

  @override
  String get accesoCorreoEjemplo => 'ejemplo@correo.com';

  @override
  String get accesoEscribeContrasena => 'Escribe tu contraseña';

  @override
  String get accesoOlvidasteContrasena => '¿Olvidaste tu contraseña?';

  @override
  String get accesoAceptaAviso =>
      'Acepta el aviso de datos personales para continuar.';

  @override
  String get accesoTuNombre => 'Tu nombre';

  @override
  String get accesoNombre => 'Nombre';

  @override
  String get accesoEscribeNombre => 'Escribe tu nombre';

  @override
  String get accesoMinimoCaracteres => 'Mínimo 8 caracteres';

  @override
  String get accesoContrasenaCorta =>
      'La contraseña necesita al menos 8 caracteres';

  @override
  String get accesoAceptoAviso => 'Acepto el aviso de datos personales';

  @override
  String get accesoLeerAviso => 'Leer el aviso';

  @override
  String get accesoRegistrarme => 'Registrarme';

  @override
  String get accesoNotaDemostracion =>
      'Demostración: todavía no se envían correos.';

  @override
  String get accesoNotaSpam =>
      'Revisa también la carpeta de correo no deseado.';

  @override
  String get accesoSolicitudRecibida => 'Solicitud recibida';

  @override
  String get accesoRecuperarContrasena => 'Recuperar contraseña';

  @override
  String get accesoEnviando => 'Enviando…';

  @override
  String get accesoEnviar => 'Enviar';

  @override
  String get accesoOContinuaCon => 'o continúa con';

  @override
  String get accesoO => 'o';

  @override
  String get accesoGoogleSimulado => 'Continuar con Google (simulado)';

  @override
  String get accesoGoogle => 'Continuar con Google';

  @override
  String get accesoCreaTuCuenta => 'Crea tu cuenta';

  @override
  String get accesoComoUsar => '¿Cómo vas a usar Surca?';

  @override
  String get accesoCrearCuenta => 'Crear cuenta';

  @override
  String get accesoUnete => 'Únete a Surca';

  @override
  String get accesoHolaDeNuevo => 'Hola de nuevo';

  @override
  String get accesoSeParte => 'Sé parte de nuestra comunidad';

  @override
  String get accesoBuenoVerte => '¡Qué bueno tenerte de vuelta!';

  @override
  String get accesoRolProductor => 'Vendo lo que cultivo o produzco';

  @override
  String get accesoRolComprador => 'Compro directo a productores de Loja';

  @override
  String get accesoBienvenido => '¡Bienvenido!';

  @override
  String get accesoOExplora => 'o explora sin cuenta';

  @override
  String get accesoEresRepartidor => '¿Eres repartidor?';

  @override
  String get accesoRegistrateAqui => 'Regístrate aquí';

  @override
  String get accesoYaTienesCuenta => '¿Ya tienes cuenta?';

  @override
  String get accesoSinCuenta => '¿Aún no tienes cuenta?';

  @override
  String get accesoEntraYSigue => 'Entra y sigue donde lo dejaste.';

  @override
  String get accesoCreaLaTuya =>
      'Crea la tuya y conéctate con los productores de Loja.';

  @override
  String get accesoAbreCorreo =>
      'Ábrelo para activar tu cuenta: Surca entra sola en unos segundos. Si no lo encuentras, revisa la carpeta de spam.';

  @override
  String get accesoAvisoTexto =>
      'Usaremos tu nombre, tu correo y, si los escribes, tu teléfono y tu sector solo para manejar tu cuenta y tus pedidos en Surca. Según la Ley de Protección de Datos Personales puedes pedir verlos, corregirlos o eliminarlos.';

  @override
  String get accesoRecuperarExplicacion =>
      'Escribe tu correo y te enviaremos los pasos para crear una contraseña nueva.';

  @override
  String get accesoConecta =>
      'Conecta con el campo lojano y compra fresco directo del productor';

  @override
  String accesoReenviarEn(int segundos) {
    return 'Reenviar en $segundos s';
  }

  @override
  String accesoRecuperarEnviado(String nota) {
    return 'Si ese correo está registrado, recibirás los pasos para crear una contraseña nueva.\n\n$nota';
  }

  @override
  String get legalTerminos => 'Términos y condiciones';

  @override
  String get legalPrivacidad => 'Política de privacidad';

  @override
  String get legalCookies => 'Política de cookies';

  @override
  String get legalAceptoInicio => 'Acepto los ';

  @override
  String get legalAceptoPrivacidad => 'Acepto la ';

  @override
  String get legalAceptaParaContinuar =>
      'Acepta los términos y la política de privacidad para continuar.';

  @override
  String legalVersion(String version, String fecha) {
    return 'Versión $version · vigente desde $fecha';
  }

  @override
  String get legalAvisoPrueba =>
      'Surca es un proyecto de la UIDE Loja. Esta es una versión de prueba y los datos de ejemplo son simulados.';

  @override
  String get legalRevisionPendiente =>
      'Borrador por revisar antes de publicar la app.';

  @override
  String get cookiesTitulo => 'Usamos almacenamiento en tu navegador';

  @override
  String get cookiesTexto =>
      'Guardamos lo necesario para mantener tu sesión y recordar esta elección. No usamos publicidad ni analítica. Puedes cambiarla cuando quieras.';

  @override
  String get cookiesNecesarias => 'Necesarias';

  @override
  String get cookiesNecesariasDetalle =>
      'Mantienen tu sesión y recuerdan esta elección. Siempre activas.';

  @override
  String get cookiesPreferencias => 'Preferencias';

  @override
  String get cookiesPreferenciasDetalle =>
      'Recuerdan tu idioma y el modo oscuro.';

  @override
  String get cookiesAceptarTodas => 'Aceptar todas';

  @override
  String get cookiesSoloNecesarias => 'Solo las necesarias';

  @override
  String get cookiesPersonalizar => 'Personalizar';

  @override
  String get cookiesGuardar => 'Guardar mi elección';

  @override
  String get cookiesMasInformacion => 'Más información';

  @override
  String get cookiesPreferenciasMenu => 'Preferencias de cookies';
}
