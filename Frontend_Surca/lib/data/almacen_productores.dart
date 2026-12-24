import '../models/perfil_productor.dart';
import '../models/producto.dart';
import 'nube/nube.dart';

/// Locales de muestra, para trabajar sin la API. SON SIMULADOS: los nombres y
/// las historias son inventados y no corresponden a productores reales.
const perfilesEjemplo = <PerfilProductor>[
  PerfilProductor(
    nombreLocal: 'Finca La Esperanza',
    tipo: 'Finca',
    origen: 'Parroquia San Lucas, Loja',
    historia:
        'Papas y tubérculos de la sierra, sembrados con la lluvia de la '
        'temporada.',
    esSimulado: true,
  ),
  PerfilProductor(
    nombreLocal: 'Hacienda San Pedro',
    tipo: 'Hacienda',
    origen: 'Parroquia Malacatos, Loja',
    historia: 'Frutas del valle que se cosechan maduras y salen el mismo día.',
    esSimulado: true,
  ),
  PerfilProductor(
    nombreLocal: 'Granja El Mirador',
    tipo: 'Granja',
    origen: 'Parroquia Vilcabamba, Loja',
    historia: 'Queso fresco y huevos de gallinas criadas en el campo.',
    esSimulado: true,
  ),
];

/// Locales de los productores que se registraron desde la app. Viven SOLO EN
/// MEMORIA mientras no exista la API real.
class AlmacenProductores {
  AlmacenProductores._();

  static final instancia = AlmacenProductores._();

  final Map<String, PerfilProductor> _propios = {};

  /// Los locales de otros productores, traídos de la nube.
  List<PerfilProductor> _remotos = [];

  /// Guarda los locales que llegaron de la nube para mostrarlos en el catálogo.
  void cargarRemotos(List<PerfilProductor> perfiles) => _remotos = perfiles;

  /// El local de la cuenta con ese correo, si ya lo llenó.
  PerfilProductor? de(String correo) => _propios[correo];

  void guardar(String correo, PerfilProductor perfil) =>
      _propios[correo] = perfil;

  /// Los registrados (del más reciente al más antiguo) y luego los de muestra.
  List<PerfilProductor> todos() => Nube.instancia is NubeConPedidos
      // Con la API solo salen los locales de verdad, sin los de muestra.
      ? _remotos
      : [
          ..._propios.values.toList().reversed,
          for (final r in _remotos)
            if (!_propios.values.any((p) => p.nombreLocal == r.nombreLocal)) r,
          ...perfilesEjemplo,
        ];

  PerfilProductor? porNombre(String nombre) {
    for (final perfil in todos()) {
      if (perfil.nombreLocal == nombre) return perfil;
    }
    return null;
  }

  /// El local que se enseña al comprador. Los productos de muestra (con dibujo
  /// de la app) toman los datos de su local de muestra, que es simulado.
  PerfilProductor? paraMostrar(String nombre, List<Producto> productos) {
    final perfil = porNombre(nombre);
    if (perfil != null) return perfil;
    final esDeMuestra = productos.any(
      (p) => p.productor == nombre && p.imagen.startsWith('assets/'),
    );
    if (!esDeMuestra) return null;
    return perfilesEjemplo.where((p) => p.nombreLocal == nombre).firstOrNull;
  }

  /// Si otro local ya usa ese nombre. Se ignoran mayúsculas y la cuenta que
  /// está editando el suyo.
  bool nombreEnUso(String nombre, {String? exceptoCorreo}) {
    final clave = nombre.trim().toLowerCase();
    for (final p in perfilesEjemplo) {
      if (p.nombreLocal.toLowerCase() == clave) return true;
    }
    return _propios.entries.any(
      (e) =>
          e.key != exceptoCorreo && e.value.nombreLocal.toLowerCase() == clave,
    );
  }

  /// Borra lo registrado. Lo usan las pruebas.
  void limpiar() {
    _propios.clear();
    _remotos = [];
  }
}
