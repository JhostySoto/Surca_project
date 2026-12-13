import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../models/pedido.dart';
import '../../models/perfil_productor.dart';
import '../../models/producto.dart';
import '../../models/usuario.dart';
import '../api_simulada.dart';
import 'nube.dart';
import 'nube_firestore.dart';
import '../../l10n/traductor.dart';

/// Dirección de la API, que se indica al arrancar la app:
/// `flutter run --dart-define=SURCA_API=http://localhost:3000/api`
/// Si va vacía, la app sigue usando Firestore. Aquí nunca van claves.
const direccionApi = String.fromEnvironment('SURCA_API');

/// Las cuentas siguen en Firebase Authentication (se heredan de
/// [NubeFirestore]); los datos van y vienen de la API de Surca.
class NubeApi extends NubeFirestore implements NubeConPedidos {
  NubeApi(this.base, {http.Client? cliente, Future<String?> Function()? token})
    : _cliente = cliente ?? http.Client(),
      _token = token ?? _tokenDeFirebase;

  final String base;
  final http.Client _cliente;
  final Future<String?> Function() _token;

  static Future<String?> _tokenDeFirebase() async =>
      FirebaseAuth.instance.currentUser?.getIdToken();

  static const _espera = Duration(seconds: 15);

  /// Se llama cuando el servidor da la sesión por vencida.
  static void Function()? alVencer;
  static ApiException get _sinConexion => ApiException(
    'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.'.tr,
  );

  /// Último producto propio que se vio, para avisar al servidor qué cantidad
  /// tenía la persona delante al cambiarla.
  final Map<String, Producto> _vistos = {};

  /// La app nombra la segunda presentación "id#unidad"; la API tiene su id.
  final Map<String, String> _idsSegunda = {};

  /// Llama a la API. Devuelve el JSON, o null si la respuesta está en [nulos].
  Future<dynamic> _pedir(
    String metodo,
    String ruta, {
    Object? cuerpo,
    Set<int> nulos = const {},
  }) async {
    final http.Response respuesta;
    var conSesion = false;
    try {
      final pedido = http.Request(metodo, Uri.parse('$base$ruta'));
      final token = await _token().timeout(_espera);
      if (token != null) pedido.headers['authorization'] = 'Bearer $token';
      conSesion = token != null;
      if (cuerpo != null) {
        pedido.headers['content-type'] = 'application/json';
        pedido.body = jsonEncode(cuerpo);
      }
      respuesta = await http.Response.fromStream(
        await _cliente.send(pedido).timeout(_espera),
      ).timeout(_espera);
    } catch (_) {
      throw _sinConexion;
    }
    if (nulos.contains(respuesta.statusCode)) return null;
    dynamic datos;
    try {
      datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
    } catch (_) {
      throw _sinConexion;
    }
    if (respuesta.statusCode == 401 && conSesion) alVencer?.call();
    if (respuesta.statusCode >= 300) {
      final mensaje = datos is Map ? datos['mensaje'] : null;
      throw mensaje is String ? ApiException(mensaje.tr) : _sinConexion;
    }
    return datos;
  }

  Future<List<Map<String, dynamic>>> _lista(String ruta) async =>
      ((await _pedir('GET', ruta)) as List).cast<Map<String, dynamic>>();

  Producto _producto(Map<String, dynamic> json) {
    final producto = Producto.fromJson(json);
    if (json['otra_presentacion'] case final Map<String, dynamic> otra) {
      _idsSegunda['${producto.id}#${otra['unidad']}'] = otra['id'] as String;
    }
    return producto;
  }

  @override
  Future<void> anularSesion() async {
    try {
      // El token se toma ya; la respuesta no se espera para no frenar la salida.
      final token = await _token().timeout(const Duration(seconds: 3));
      if (token == null) return;
      unawaited(
        _cliente
            .post(
              Uri.parse('$base/usuarios/salir'),
              headers: {'authorization': 'Bearer $token'},
            )
            .timeout(_espera)
            .then<void>((_) {}, onError: (_) {}),
      );
    } catch (_) {
      // Sin conexión la sesión vence sola a la hora.
    }
  }

  /// Rutas /admin/... El servidor revisa en cada una que la cuenta sea de
  /// administrador.
  Future<dynamic> pedirAdmin(String metodo, String ruta, [Object? cuerpo]) =>
      _pedir(metodo, '/admin/$ruta', cuerpo: cuerpo);

  // Cuenta

  @override
  Future<Usuario?> leerUsuario(String uid) async {
    final d = await _pedir('GET', '/usuarios/yo', nulos: {404});
    return d == null ? null : _usuario(d as Map<String, dynamic>);
  }

  Usuario _usuario(Map<String, dynamic> d) => Usuario(
    nombre: d['nombre'] as String,
    correo: d['correo'] as String,
    rol: Rol.values.byName(d['rol'] as String),
    telefono: d['telefono'] as String? ?? '',
    sector: d['sector'] as String? ?? '',
  );

  @override
  Future<void> guardarUsuario(String uid, Usuario usuario) async {
    // Si el perfil ya existe se devuelve el guardado y solo se cambia lo nuevo.
    final guardado = _usuario(
      await _pedir(
        'POST',
        '/usuarios/perfil',
        cuerpo: {'nombre': usuario.nombre, 'rol': usuario.rol.name},
      ) as Map<String, dynamic>,
    );
    if (guardado.nombre == usuario.nombre &&
        guardado.telefono == usuario.telefono &&
        guardado.sector == usuario.sector) {
      return;
    }
    await _pedir(
      'PATCH',
      '/usuarios/yo',
      cuerpo: {
        'nombre': usuario.nombre,
        'telefono': usuario.telefono,
        'sector': usuario.sector,
      },
    );
  }

  // Locales

  PerfilProductor _local(Map<String, dynamic> d) => PerfilProductor(
    nombreLocal: d['nombre_local'] as String,
    tipo: d['tipo'] as String,
    origen: d['origen'] as String,
    historia: d['historia'] as String? ?? '',
    telefono: d['telefono'] as String? ?? '',
  );

  @override
  Future<PerfilProductor?> leerPerfil(String uid) async {
    // 404: aún no lo llena. 403: aún no verifica su correo.
    final d = await _pedir('GET', '/productores/yo', nulos: {403, 404});
    return d == null ? null : _local(d as Map<String, dynamic>);
  }

  @override
  Future<void> guardarPerfil(String uid, PerfilProductor perfil) => _pedir(
    'PUT',
    '/productores/yo',
    cuerpo: {
      'nombre_local': perfil.nombreLocal.trim(),
      'tipo': perfil.tipo,
      'origen': perfil.origen.trim(),
      'historia': perfil.historia.trim(),
      'telefono': perfil.telefono.trim(),
    },
  );

  @override
  Future<List<({String uid, PerfilProductor perfil})>> perfiles() async => [
    for (final d in await _lista('/productores'))
      (uid: d['id'] as String, perfil: _local(d)),
  ];

  // Productos

  @override
  Future<List<({String uid, Producto producto})>> productos() async => [
    for (final d in await _lista('/productos'))
      (uid: d['productor_id'] as String, producto: _producto(d)),
  ];

  @override
  Future<List<Producto>> misProductos() async {
    final propios = [
      for (final d in await _lista('/mis-productos')) _producto(d),
    ];
    for (final p in propios) {
      _vistos[p.id] = p;
    }
    return propios;
  }

  @override
  Future<Producto> publicarProducto({
    required String nombre,
    required Categoria categoria,
    required int precioCentavos,
    required String unidad,
    required int cantidad,
    required String descripcion,
    required String claveIdempotencia,
  }) async => _producto(
    await _pedir(
      'POST',
      '/productos',
      cuerpo: {
        'nombre': nombre.trim(),
        'categoria': categoria.name,
        'precio_centavos': precioCentavos,
        'unidad': unidad,
        'cantidad': cantidad,
        'descripcion': descripcion.trim(),
        'clave_idempotencia': claveIdempotencia,
      },
    ) as Map<String, dynamic>,
  );

  @override
  Future<Producto> cambiarProducto(Producto producto) async {
    if (!_vistos.containsKey(producto.id)) await misProductos();
    final antes = _vistos[producto.id];
    if (antes == null) {
      throw ApiException('No encontramos ese producto.'.tr);
    }

    await _cambiarPrecio(producto.id, {
      if (producto.nombre.trim() != antes.nombre) 'nombre': producto.nombre,
      if (producto.precioCentavos != antes.precioCentavos)
        'precio_centavos': producto.precioCentavos,
    });
    await _cambiarCantidad(
      producto.id,
      antes.cantidadDisponible,
      producto.cantidadDisponible,
    );

    final otra = producto.otraPresentacion;
    final vieja = antes.otraPresentacion;
    final idOtra = otra == null
        ? null
        : _idsSegunda['${producto.id}#${otra.unidad}'];
    if (otra != null && vieja != null && idOtra != null) {
      await _cambiarPrecio(idOtra, {
        if (otra.precioCentavos != vieja.precioCentavos)
          'precio_centavos': otra.precioCentavos,
      });
      await _cambiarCantidad(
        idOtra,
        vieja.cantidadDisponible,
        otra.cantidadDisponible,
      );
    }
    final propios = await misProductos();
    return propios.firstWhere(
      (p) => p.id == producto.id,
      orElse: () => producto,
    );
  }

  Future<void> _cambiarPrecio(String id, Map<String, Object> cambios) async {
    if (cambios.isEmpty) return;
    await _pedir('PATCH', '/productos/$id', cuerpo: cambios);
  }

  Future<void> _cambiarCantidad(String id, int visto, int nuevo) async {
    if (visto == nuevo) return;
    try {
      await _pedir(
        'POST',
        '/productos/$id/disponibilidad',
        cuerpo: {'disponible_visto': visto, 'disponible_nuevo': nuevo},
      );
    } on ApiException {
      // Pudo entrar un pedido: se olvida lo visto para leerlo de nuevo.
      _vistos.clear();
      rethrow;
    }
  }

  @override
  Future<void> eliminarProducto(String uid, String id) =>
      // No se borra: se retira del catálogo, porque puede tener pedidos.
      _pedir('PATCH', '/productos/$id', cuerpo: {'activo': false});

  /// La API arma el nombre del local al responder: no hay nada que renombrar.
  @override
  Future<void> renombrarProductos(String uid, String nombreLocal) async {}

  /// En la API se publica con [publicarProducto] y se cambia con
  /// [cambiarProducto].
  @override
  Future<void> guardarProducto(String uid, Producto producto) =>
      cambiarProducto(producto);

  // Pedidos

  @override
  Future<Pedido> crearPedido({
    required Producto producto,
    required int cantidad,
    required String claveIdempotencia,
  }) async {
    final id = producto.id.contains('#')
        ? _idsSegunda[producto.id]
        : producto.id;
    if (id == null) {
      throw ApiException('Vuelve a abrir el catálogo e inténtalo otra vez.'.tr);
    }
    return Pedido.fromJson(
      await _pedir(
        'POST',
        '/pedidos',
        cuerpo: {
          'producto_id': id,
          'cantidad': cantidad,
          'precio_unitario_centavos': producto.precioCentavos,
          'clave_idempotencia': claveIdempotencia,
        },
      ) as Map<String, dynamic>,
    );
  }

  @override
  Future<List<Pedido>> misPedidos() async => [
    for (final d in await _lista('/pedidos')) Pedido.fromJson(d),
  ];

  @override
  Future<List<PedidoRecibido>> pedidosRecibidos() async => [
    for (final d in await _lista('/pedidos/recibidos'))
      (pedido: Pedido.fromJson(d), comprador: d['comprador'] as String),
  ];

  @override
  Future<void> cambiarEstadoPedido(String id, EstadoPedido estado) =>
      _pedir('PATCH', '/pedidos/$id/estado', cuerpo: {'estado': estado.name});
}
