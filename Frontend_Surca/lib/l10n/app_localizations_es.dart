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
}
