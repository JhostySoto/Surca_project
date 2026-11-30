import 'package:flutter/widgets.dart';

import 'producto.dart';

/// Qué productos quiere ver la persona: texto buscado, categoría y favoritos.
///
/// La crea y la libera la pantalla, porque la cambian el catálogo, las
/// categorías y el perfil. Solo avisa a los widgets que la escuchan.
class FiltroCatalogo extends ChangeNotifier {
  FiltroCatalogo() {
    busqueda.addListener(_alEscribir);
  }

  final busqueda = TextEditingController();
  String _texto = '';
  Categoria? _categoria;
  bool _soloFavoritos = false;

  /// Categoría elegida; null muestra todas.
  Categoria? get categoria => _categoria;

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

  void verFavoritos() {
    _soloFavoritos = true;
    _categoria = null;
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
    elegirCategoria(categoria);
  }

  /// Los productos que cumplen con lo elegido.
  List<Producto> aplicar(List<Producto> productos, Set<String> favoritos) {
    final buscado = _sinTildes(busqueda.text.trim());
    return [
      for (final p in productos)
        if ((_categoria == null || p.categoria == _categoria) &&
            (!_soloFavoritos || favoritos.contains(p.id)) &&
            _sinTildes('${p.nombre} ${p.categoria.etiqueta}').contains(buscado))
          p,
    ];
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
    busqueda.dispose();
    super.dispose();
  }
}
