import 'dart:typed_data';

import 'api_simulada.dart';
import 'disponibilidad.dart';
import 'entrega_ejemplo.dart';
import 'nube/nube.dart';
import 'nube/nube_api.dart';
import '../l10n/traductor.dart';

/// Una fila tal como la devuelve la API de administración.
typedef Fila = Map<String, dynamic>;

/// Qué hacer con una foto marcada como sospechosa.
enum DecisionFoto { aprobar, rechazar, bloquear }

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

  /// Solo para el superadministrador.
  Future<void> cambiarRol(String id, String rol);
  Future<void> bloquearProducto(String id, bool bloqueado, String motivo);

  /// Fotos que la revisión automática dejó pendientes de aprobar.
  Future<List<Fila>> alertas();
  Future<void> resolverAlerta(String id, DecisionFoto decision);

  /// La demanda estimada, una fila por producto y semana.
  Future<List<Fila>> estimaciones();

  /// Los repartidores con sus datos y el estado de su revisión.
  Future<List<Fila>> repartidores();

  /// La foto de evidencia ('vehiculo', 'vehiculo2' o 'licencia'), o null si no la subió.
  Future<Uint8List?> documento(String id, String documento);
  Future<void> revisarRepartidor(String id, bool aprobado, String motivo);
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
  Future<List<Fila>> productos() async => [
    for (final p in await _lista('productos'))
      // Las fotos subidas llegan como ruta del servidor.
      '${p['imagen'] ?? ''}'.startsWith('/')
          ? {...p, 'imagen': '${nube.base}${p['imagen']}'}
          : p,
  ];

  @override
  Future<List<Fila>> pedidos() => _lista('pedidos');

  @override
  Future<List<Fila>> acciones() => _lista('acciones');

  @override
  Future<List<Fila>> alertas() async {
    try {
      return [
        for (final a in await _lista('alertas'))
          {...a, 'imagen': '${nube.base}${a['imagen']}'},
      ];
    } on ApiException {
      // Una API que todavía no las tiene no debe dejar sin panel al resto.
      return const [];
    }
  }

  @override
  Future<List<Fila>> estimaciones() async {
    try {
      return await _lista('ia');
    } on ApiException {
      // Una API que todavía no las entrega no debe dejar sin panel al resto.
      return const [];
    }
  }

  @override
  Future<void> resolverAlerta(String id, DecisionFoto decision) =>
      nube.pedirAdmin('PATCH', 'alertas/$id', {'decision': decision.name});

  @override
  Future<List<Fila>> repartidores() async {
    try {
      return await _lista('repartidores');
    } on ApiException {
      // Una API que todavía no revisa no debe dejar sin panel al resto.
      return const [];
    }
  }

  @override
  Future<Uint8List?> documento(String id, String documento) =>
      nube.leerDocumento(id, documento);

  @override
  Future<void> revisarRepartidor(String id, bool aprobado, String motivo) =>
      nube.pedirAdmin('PATCH', 'repartidores/$id/revision', {
        'decision': aprobado ? 'aprobado' : 'rechazado',
        'motivo': motivo,
      });

  @override
  Future<void> cambiarRol(String id, String rol) =>
      nube.pedirAdmin('PATCH', 'usuarios/$id/rol', {'rol': rol});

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
      'estrellas': 4.8,
      'opiniones': 12,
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
    {
      'id': 'u5',
      'nombre': 'Persona simulada 3',
      'correo': 'persona3@ejemplo.test',
      'rol': 'productor',
      'activo': true,
      'creado_en': '2026-11-21T10:00:00Z',
      'estrellas': 4.5,
      'opiniones': 6,
      'local': {
        'nombre_local': 'Granja simulada',
        'tipo': 'Granja',
        'origen': 'Vilcabamba',
        'historia': 'Local inventado para la demostración.',
      },
    },
    {
      'id': 'u6',
      'nombre': 'Persona simulada 4',
      'correo': 'persona4@ejemplo.test',
      'rol': 'productor',
      'activo': true,
      'creado_en': '2026-11-22T10:00:00Z',
      'estrellas': 5.0,
      'opiniones': 3,
      'local': {
        'nombre_local': 'Huerta simulada',
        'tipo': 'Huerta',
        'origen': 'Malacatos',
        'historia': 'Local inventado para la demostración.',
      },
    },
    // Los mismos dos repartidores de ejemplo que cuenta el resumen.
    for (final (id, nombre, correo, creado) in [
      ('u3', repartidorEjemplo.nombre, 'repartidor1', '2026-11-18T09:00:00Z'),
      ('u4', 'Repartidor de Prueba', 'repartidor2', '2026-11-19T09:00:00Z'),
    ])
      {
        'id': id,
        'nombre': nombre,
        'correo': '$correo@ejemplo.test',
        'rol': 'repartidor',
        if (id == 'u3') ...{
          'estrellas': double.parse(
            repartidorEjemplo.calificacion.replaceAll(',', '.'),
          ),
          'opiniones': 18,
        },
        'activo': true,
        'creado_en': creado,
        'local': null,
      },
  ];

  final List<Fila> _productos = [
    {
      'id': 'p1',
      'imagen': 'assets/images/productos/papa.jpg',
      'nombre': 'Papa chola (simulada)',
      'categoria': 'tuberculos',
      'precio_centavos': 45,
      'unidad': 'libra',
      'cantidad_disponible': 50,
      'productor': 'Finca simulada',
      'productor_id': 'u1',
      'publicado': true,
      'bloqueado': false,
      'creado_en': '2026-11-25T09:00:00Z',
    },
    {
      'id': 'p2',
      'imagen': 'assets/images/productos/mango.jpg',
      'nombre': 'Mango (simulado)',
      'categoria': 'frutas',
      'precio_centavos': 50,
      'unidad': 'unidad',
      'cantidad_disponible': 40,
      'productor': 'Finca simulada',
      'productor_id': 'u1',
      'publicado': true,
      'bloqueado': false,
      'creado_en': '2026-11-28T09:00:00Z',
    },
    {
      'id': 'p3',
      'imagen': 'assets/images/productos/queso.jpg',
      'nombre': 'Queso fresco (simulado)',
      'categoria': 'lacteos',
      'precio_centavos': 250,
      'unidad': 'libra',
      'cantidad_disponible': 20,
      'productor': 'Granja simulada',
      'productor_id': 'u5',
      'publicado': true,
      'bloqueado': false,
      'creado_en': '2026-11-23T09:00:00Z',
    },
    {
      'id': 'p4',
      'imagen': '',
      'nombre': 'Café de altura (simulado)',
      'categoria': 'otros',
      'precio_centavos': 600,
      'unidad': 'libra',
      'cantidad_disponible': 20,
      'productor': 'Huerta simulada',
      'productor_id': 'u6',
      'publicado': true,
      'bloqueado': false,
      'creado_en': '2026-11-24T09:00:00Z',
    },
    {
      'id': 'p5',
      'imagen': 'assets/images/productos/huevos.jpg',
      'nombre': 'Huevos de campo (simulados)',
      'categoria': 'otros',
      'precio_centavos': 450,
      'unidad': 'cubeta',
      'cantidad_disponible': 20,
      'productor': 'Granja simulada',
      'productor_id': 'u5',
      'publicado': true,
      'bloqueado': false,
      'creado_en': '2026-11-25T09:00:00Z',
    },
  ];

  // DATOS SIMULADOS: pedidos inventados de las últimas dos semanas, con fecha
  // relativa a hoy para que el gráfico de pedidos por día tenga algo que
  // mostrar.
  final List<Fila> _pedidos = _pedidosSimulados(DateTime.now());

  static List<Fila> _pedidosSimulados(DateTime hoy) {
    const productos = [
      ('Papa chola (simulada)', 'libra', 45, 'Finca simulada'),
      ('Mango (simulado)', 'unidad', 50, 'Finca simulada'),
      ('Queso fresco (simulado)', 'libra', 250, 'Granja simulada'),
      ('Café de altura (simulado)', 'libra', 600, 'Huerta simulada'),
      ('Huevos de campo (simulados)', 'cubeta', 450, 'Granja simulada'),
    ];
    // (días atrás, producto, cantidad, estado)
    const filas = [
      (0, 0, 4, 'enviado'),
      (0, 2, 1, 'enviado'),
      (1, 1, 6, 'confirmado'),
      (1, 3, 2, 'enviado'),
      (2, 0, 10, 'confirmado'),
      (2, 4, 1, 'entregado'),
      (3, 2, 2, 'entregado'),
      (4, 0, 5, 'entregado'),
      (4, 3, 1, 'rechazado'),
      (5, 1, 12, 'entregado'),
      (6, 4, 2, 'entregado'),
      (6, 0, 8, 'entregado'),
      (6, 2, 1, 'entregado'),
      (8, 3, 3, 'entregado'),
      (9, 0, 6, 'rechazado'),
      (10, 1, 4, 'entregado'),
      (11, 4, 1, 'entregado'),
      (12, 0, 3, 'entregado'),
      (13, 2, 2, 'entregado'),
    ];
    return [
      for (final (i, f) in filas.indexed)
        {
          'id': 'o${i + 1}',
          'producto': productos[f.$2].$1,
          'unidad': productos[f.$2].$2,
          'cantidad': f.$3,
          'total_centavos': productos[f.$2].$3 * f.$3,
          'estado': f.$4,
          'creado_en': hoy
              .subtract(Duration(days: f.$1, hours: i % 5))
              .toUtc()
              .toIso8601String(),
          'comprador': 'Persona simulada 2',
          'productor': productos[f.$2].$4,
          'productor_id': switch (productos[f.$2].$4) {
            'Granja simulada' => 'u5',
            'Huerta simulada' => 'u6',
            _ => 'u1',
          },
        },
    ];
  }

  // DATOS SIMULADOS: acciones inventadas. Cada cambio se deshizo después, así
  // que coinciden con cómo están hoy la cuenta y el producto.
  final List<Fila> _acciones = [
    for (final (i, (dias, accion, objetivo, motivo)) in const [
      (1, 'mostrar_producto', 'Mango (simulado)', ''),
      (2, 'ocultar_producto', 'Mango (simulado)', 'Foto equivocada (simulado)'),
      (4, 'activar_cuenta', 'Persona simulada 1', ''),
      (
        5,
        'desactivar_cuenta',
        'Persona simulada 1',
        'Datos por revisar (simulado)',
      ),
    ].indexed)
      {
        'id': 's$i',
        'accion': accion,
        'motivo': motivo,
        'objetivo': objetivo,
        'admin': 'Administrador de Prueba',
        'creado_en': DateTime.now()
            .subtract(Duration(days: dias, hours: i))
            .toIso8601String(),
      },
  ];

  // DATOS SIMULADOS: la IA todavía no revisa nada. Las fotos son los dibujos
  // de la app, sin contenido sensible.
  final List<Fila> _alertas = [
    {
      'id': 'f1',
      'producto': 'Papa chola (simulada)',
      'productor': 'Finca simulada',
      'productor_id': 'u1',
      'motivo': 'violencia',
      'puntaje': 62,
      'imagen': 'assets/images/productos/papa.jpg',
    },
    {
      'id': 'f2',
      'producto': 'Mango (simulado)',
      'productor': 'Finca simulada',
      'productor_id': 'u1',
      'motivo': 'sexual',
      'puntaje': 48,
      'imagen': 'assets/images/productos/mango.jpg',
    },
  ];

  @override
  Future<List<Fila>> alertas() => _tras(_copia(_alertas));

  @override
  Future<void> resolverAlerta(String id, DecisionFoto decision) async {
    await Future<void>.delayed(demora);
    final alerta = _buscar(_alertas, id);
    final producto = alerta['producto'] as String;
    if (decision == DecisionFoto.aprobar) {
      _anotar('aprobar_producto', producto, '');
    } else {
      _anotar('rechazar_producto', producto, 'Foto sospechosa (simulado)');
    }
    _alertas.remove(alerta);
    if (decision == DecisionFoto.bloquear) {
      await cambiarCuenta(
        alerta['productor_id'] as String,
        false,
        'Foto sospechosa (simulado)',
      );
    }
  }

  // DATOS SIMULADOS: uno ya aprobado y otro esperando revisión, sin fotos.
  final List<Fila> _repartidores = [
    for (final (id, placa, revision) in const [
      ('u3', 'ABC-1234', 'aprobado'),
      ('u4', 'XYZ-9876', 'pendiente'),
    ])
      {
        'id': id,
        'telefono': '0900000000',
        'sector': 'Loja, Loja',
        'vehiculo': 'Moto',
        'placa': placa,
        'cedula': '0000000000',
        'revision': revision,
        'revision_motivo': '',
      },
  ];

  @override
  Future<List<Fila>> repartidores() => _tras([
    for (final r in _repartidores)
      {..._buscar(_usuarios, r['id'] as String), ...r},
  ]);

  @override
  Future<Uint8List?> documento(String id, String documento) => _tras(null);

  @override
  Future<void> revisarRepartidor(
    String id,
    bool aprobado,
    String motivo,
  ) async {
    await Future<void>.delayed(demora);
    _buscar(_repartidores, id)
      ..['revision'] = aprobado ? 'aprobado' : 'rechazado'
      ..['revision_motivo'] = motivo;
    _anotar(
      aprobado ? 'aprobar_repartidor' : 'rechazar_repartidor',
      _buscar(_usuarios, id)['nombre'] as String,
      motivo,
    );
  }

  Future<T> _tras<T>(T valor) => Future.delayed(demora, () => valor);

  List<Fila> _copia(List<Fila> filas) => [for (final f in filas) Fila.of(f)];

  @override
  Future<Fila> resumen() {
    int contar(List<Fila> filas, bool Function(Fila) si) =>
        filas.where(si).length;
    final repartidores = AlmacenDisponibilidad.simulados();
    return _tras({
      'repartidores': repartidores.total,
      // Quien no está aprobado todavía no cuenta como activo.
      'repartidores_activos':
          repartidores.activos -
          _repartidores.where((r) {
            final nombre = _buscar(_usuarios, r['id'] as String)['nombre'];
            return r['revision'] != 'aprobado' &&
                AlmacenDisponibilidad.de(nombre as String);
          }).length,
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

  /// Estimaciones inventadas.
  @override
  Future<List<Fila>> estimaciones() => _tras([
    for (final (semana, cantidad) in [('2027-01-03', 42), ('2027-01-10', 47)])
      {
        'producto_id': 'p1',
        'producto': 'Producto simulado',
        'productor': 'Finca simulada',
        'unidad': 'kg',
        'disponible': 60,
        'precio_centavos': 150,
        'semana_inicio': semana,
        'cantidad': cantidad,
        'es_simulado': true,
      },
  ]);

  @override
  Future<void> cambiarRol(String id, String rol) async {
    await Future<void>.delayed(demora);
    final cuenta = _buscar(_usuarios, id)..['rol'] = rol;
    _anotar('cambiar_rol', cuenta['nombre'] as String, '');
  }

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
