import 'api_simulada.dart';
import 'nube/nube.dart';
import 'nube/nube_api.dart';
import '../l10n/traductor.dart';

/// Una fila tal como la devuelve la API de administración.
typedef Fila = Map<String, dynamic>;

/// Lo que el administrador puede ver y hacer (rutas /api/admin/...).
abstract class ApiAdmin {
  /// La de verdad si la app está conectada a la API. Si no, la simulada, que la
  /// pantalla marca como "Datos simulados de ejemplo".
  static ApiAdmin segunLaApp() {
    final nube = Nube.instancia;
    if (nube is NubeApi && nube.uid != null) return ApiAdminNube(nube);
    return ApiAdminSimulada.instancia;
  }

  /// Verdadero si los datos que muestra son inventados.
  bool get simulada;

  Future<Fila> resumen();
  Future<List<Fila>> usuarios();
  Future<List<Fila>> productos();
  Future<List<Fila>> pedidos();
  Future<List<Fila>> acciones();
  Future<void> cambiarCuenta(String id, bool activo, String motivo);
  Future<void> bloquearProducto(String id, bool bloqueado, String motivo);
}

class ApiAdminNube implements ApiAdmin {
  ApiAdminNube(this.nube);

  final NubeApi nube;

  @override
  bool get simulada => false;

  Future<List<Fila>> _lista(String ruta) async =>
      ((await nube.pedirAdmin('GET', ruta)) as List).cast<Fila>();

  @override
  Future<Fila> resumen() async =>
      (await nube.pedirAdmin('GET', 'resumen')) as Fila;

  @override
  Future<List<Fila>> usuarios() => _lista('usuarios');

  @override
  Future<List<Fila>> productos() => _lista('productos');

  @override
  Future<List<Fila>> pedidos() => _lista('pedidos');

  @override
  Future<List<Fila>> acciones() => _lista('acciones');

  @override
  Future<void> cambiarCuenta(String id, bool activo, String motivo) =>
      nube.pedirAdmin('PATCH', 'usuarios/$id', {
        'activo': activo,
        'motivo': motivo,
      });

  @override
  Future<void> bloquearProducto(String id, bool bloqueado, String motivo) =>
      nube.pedirAdmin('PATCH', 'productos/$id', {
        'bloqueado': bloqueado,
        'motivo': motivo,
      });
}

/// DATOS SIMULADOS: personas, locales y pedidos inventados, para ver las
/// pantallas en el navegador y en las pruebas. Viven en memoria.
class ApiAdminSimulada implements ApiAdmin {
  ApiAdminSimulada({this.demora = const Duration(milliseconds: 600)});

  static final instancia = ApiAdminSimulada();

  final Duration demora;

  @override
  bool get simulada => true;

  final List<Fila> _usuarios = [
    {
      'id': 'u1',
      'nombre': 'Persona simulada 1',
      'correo': 'persona1@ejemplo.test',
      'rol': 'productor',
      'activo': true,
      'creado_en': '2026-11-20T10:00:00Z',
      'local': {
        'nombre_local': 'Finca simulada',
        'tipo': 'Finca',
        'origen': 'San Lucas',
        'historia': 'Local inventado para la demostración.',
      },
    },
    {
      'id': 'u2',
      'nombre': 'Persona simulada 2',
      'correo': 'persona2@ejemplo.test',
      'rol': 'comprador',
      'activo': true,
      'creado_en': '2026-11-24T15:30:00Z',
      'local': null,
    },
  ];

  final List<Fila> _productos = [
    {
      'id': 'p1',
      'nombre': 'Papa chola (simulada)',
      'categoria': 'tuberculos',
      'precio_centavos': 45,
      'unidad': 'libra',
      'cantidad_disponible': 50,
      'productor': 'Finca simulada',
      'publicado': true,
      'bloqueado': false,
      'creado_en': '2026-11-25T09:00:00Z',
    },
    {
      'id': 'p2',
      'nombre': 'Mango (simulado)',
      'categoria': 'frutas',
      'precio_centavos': 50,
      'unidad': 'unidad',
      'cantidad_disponible': 40,
      'productor': 'Finca simulada',
      'publicado': true,
      'bloqueado': false,
      'creado_en': '2026-11-28T09:00:00Z',
    },
  ];

  final List<Fila> _pedidos = [
    {
      'id': 'o1',
      'producto': 'Papa chola (simulada)',
      'unidad': 'libra',
      'cantidad': 5,
      'total_centavos': 225,
      'estado': 'entregado',
      'creado_en': '2026-12-01T12:00:00Z',
      'comprador': 'Persona simulada 2',
      'productor': 'Finca simulada',
    },
    {
      'id': 'o2',
      'producto': 'Mango (simulado)',
      'unidad': 'unidad',
      'cantidad': 6,
      'total_centavos': 300,
      'estado': 'enviado',
      'creado_en': '2026-12-05T18:00:00Z',
      'comprador': 'Persona simulada 2',
      'productor': 'Finca simulada',
    },
  ];

  final List<Fila> _acciones = [];

  Future<T> _tras<T>(T valor) => Future.delayed(demora, () => valor);

  List<Fila> _copia(List<Fila> filas) => [for (final f in filas) Fila.of(f)];

  @override
  Future<Fila> resumen() {
    int contar(List<Fila> filas, bool Function(Fila) si) =>
        filas.where(si).length;
    return _tras({
      'productores': contar(_usuarios, (u) => u['rol'] == 'productor'),
      'compradores': contar(_usuarios, (u) => u['rol'] == 'comprador'),
      'productos_publicados': contar(_productos, (p) => p['bloqueado'] != true),
      'productos_ocultos': contar(_productos, (p) => p['bloqueado'] == true),
      'pedidos': {
        for (final estado in [
          'enviado',
          'confirmado',
          'rechazado',
          'entregado',
        ])
          estado: contar(_pedidos, (p) => p['estado'] == estado),
      },
      'total_entregado_centavos': _pedidos
          .where((p) => p['estado'] == 'entregado')
          .fold<int>(0, (suma, p) => suma + (p['total_centavos'] as int)),
      'mas_pedidos': [
        for (final p in _pedidos)
          {
            'producto': p['producto'],
            'unidad': p['unidad'],
            'cantidad': p['cantidad'],
          },
      ],
    });
  }

  @override
  Future<List<Fila>> usuarios() => _tras(_copia(_usuarios));

  @override
  Future<List<Fila>> productos() => _tras(_copia(_productos));

  @override
  Future<List<Fila>> pedidos() => _tras(_copia(_pedidos));

  @override
  Future<List<Fila>> acciones() => _tras(_copia(_acciones));

  void _anotar(String accion, String objetivo, String motivo) =>
      _acciones.insert(0, {
        'id': 'a${_acciones.length + 1}',
        'accion': accion,
        'motivo': motivo,
        'objetivo': objetivo,
        'admin': 'Administrador de Prueba',
        'creado_en': DateTime.now().toIso8601String(),
      });

  Fila _buscar(List<Fila> filas, String id) => filas.firstWhere(
    (f) => f['id'] == id,
    orElse: () => throw ApiException('No lo encontramos.'.tr),
  );

  @override
  Future<void> cambiarCuenta(String id, bool activo, String motivo) async {
    await Future<void>.delayed(demora);
    final cuenta = _buscar(_usuarios, id)..['activo'] = activo;
    _anotar(
      activo ? 'activar_cuenta' : 'desactivar_cuenta',
      cuenta['nombre'] as String,
      motivo,
    );
  }

  @override
  Future<void> bloquearProducto(
    String id,
    bool bloqueado,
    String motivo,
  ) async {
    await Future<void>.delayed(demora);
    final producto = _buscar(_productos, id)..['bloqueado'] = bloqueado;
    _anotar(
      bloqueado ? 'ocultar_producto' : 'mostrar_producto',
      producto['nombre'] as String,
      motivo,
    );
  }
}
