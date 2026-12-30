import '../l10n/traductor.dart';
import 'package:flutter/widgets.dart';

import '../data/calificaciones.dart';
import 'producto.dart';

/// En qué orden se muestran. [recomendados] respeta el orden del catálogo.
enum OrdenCatalogo { recomendados, calificacion, menorPrecio, mayorPrecio }

/// Qué productos quiere ver la persona: texto buscado, categoría y favoritos.
///
/// La crea y la libera la pantalla, porque la cambian el catálogo, las
/// categorías y el perfil. Solo avisa a los widgets que la escuchan.
class FiltroCatalogo extends ChangeNotifier {
  FiltroCatalogo() {
    busqueda.addListener(_alEscribir);
    Calificaciones.instancia.addListener(_alCalificar);
  }

  /// Si se ordena por calificación, una nueva estrella cambia el orden.
  void _alCalificar() {
    if (_orden == OrdenCatalogo.calificacion) notifyListeners();
  }

  final busqueda = TextEditingController();
  String _texto = '';
  Categoria? _categoria;
  bool _soloFavoritos = false;
  String? _productor;
  OrdenCatalogo _orden = OrdenCatalogo.recomendados;

  OrdenCatalogo get orden => _orden;

  void elegirOrden(OrdenCatalogo orden) {
    _orden = orden;
    notifyListeners();
  }

  /// Categoría elegida; null muestra todas.
  Categoria? get categoria => _categoria;

  /// Productor elegido; null muestra todos.
  String? get productor => _productor;

  /// Muestra solo los productos marcados con el corazón.
  bool get soloFavoritos => _soloFavoritos;

  /// El controlador también avisa al mover el cursor; solo importa el texto.
  void _alEscribir() {
    if (busqueda.text == _texto) return;
    _texto = busqueda.text;
    notifyListeners();
  }

  /// Toca una pastilla del catálogo. Lo escrito en el buscador se conserva.
  void elegirCategoria(Categoria? categoria) {
    _categoria = categoria;
    _soloFavoritos = false;
    notifyListeners();
  }

  /// Muestra solo lo que ofrece un productor. Con null vuelve a ver todos.
  void elegirProductor(String? productor) {
    _productor = productor;
    _soloFavoritos = false;
    notifyListeners();
  }

  /// Quita la categoría y el productor.
  void verTodo() {
    _productor = null;
    elegirCategoria(null);
  }

  void verFavoritos() {
    _soloFavoritos = true;
    _categoria = null;
    _productor = null;
    busqueda.clear();
    notifyListeners();
  }

  void quitarFavoritos() {
    _soloFavoritos = false;
    notifyListeners();
  }

  /// Borra la búsqueda y muestra la categoría pedida (o todas).
  void reiniciar([Categoria? categoria]) {
    busqueda.clear();
    _productor = null;
    elegirCategoria(categoria);
  }

  /// Los productos que cumplen con lo elegido.
  List<Producto> aplicar(List<Producto> productos, Set<String> favoritos) {
    final buscado = _sinTildes(busqueda.text.trim());
    final visibles = [
      for (final p in productos)
        if ((_categoria == null || p.categoria == _categoria) &&
            (_productor == null || p.productor == _productor) &&
            (!_soloFavoritos || favoritos.contains(p.id)) &&
            _sinTildes('${p.nombre} ${p.nombre.tr} ${p.categoria.etiqueta}').contains(buscado))
          p,
    ];
    switch (_orden) {
      case OrdenCatalogo.recomendados:
        break;
      case OrdenCatalogo.calificacion:
        _porCalificacion(visibles);
      case OrdenCatalogo.menorPrecio:
        visibles.sort((a, b) => a.precioCentavos.compareTo(b.precioCentavos));
      case OrdenCatalogo.mayorPrecio:
        visibles.sort((a, b) => b.precioCentavos.compareTo(a.precioCentavos));
    }
    return visibles;
  }

  /// Primero los productores con mejor promedio; a igual promedio, el que
  /// tiene más opiniones. Los empates quedan como venían en el catálogo.
  static void _porCalificacion(List<Producto> productos) {
    final lugar = {for (var i = 0; i < productos.length; i++) productos[i]: i};
    double promedio(Producto p) =>
        Calificaciones.instancia.de(p.productor)?.promedio ?? 0;
    int total(Producto p) =>
        Calificaciones.instancia.de(p.productor)?.total ?? 0;
    productos.sort((a, b) {
      var orden = promedio(b).compareTo(promedio(a));
      if (orden == 0) orden = total(b).compareTo(total(a));
      return orden != 0 ? orden : lugar[a]!.compareTo(lugar[b]!);
    });
  }

  /// Para que "platano" encuentre "Plátano".
  static String _sinTildes(String texto) {
    const cambios = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
    };
    return texto.toLowerCase().split('').map((c) => cambios[c] ?? c).join();
  }

  @override
  void dispose() {
    Calificaciones.instancia.removeListener(_alCalificar);
    busqueda.dispose();
    super.dispose();
  }
}
