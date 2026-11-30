import 'plataforma_otra.dart'
    if (dart.library.js_interop) 'plataforma_web.dart'
    as plataforma;

/// Manda un texto a otras aplicaciones. En las pruebas se puede reemplazar.
class Compartidor {
  const Compartidor();

  static Compartidor instancia = const Compartidor();

  /// Si se pueden abrir enlaces hacia otras aplicaciones (por ahora, en la web).
  bool get puedeAbrir => plataforma.puedeAbrir;

  /// Si el navegador tiene su propio menú para compartir.
  bool get hayMenu => plataforma.hayMenu;

  void abrir(Uri enlace) => plataforma.abrir(enlace);

  /// Devuelve false si el menú no se pudo abrir.
  Future<bool> abrirMenu(String texto) => plataforma.abrirMenu(texto);
}
