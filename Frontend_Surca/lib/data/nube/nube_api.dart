import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../models/demanda.dart';
import '../../models/pedido.dart';
import '../../models/perfil_productor.dart';
import '../../models/producto.dart';
import '../../models/usuario.dart';
import '../api_simulada.dart';
import '../entregas.dart';
import 'nube.dart';
import 'nube_firestore.dart';
import '../../l10n/traductor.dart';

/// Dirección de la API, que se indica al arrancar la app:
/// `flutter run --dart-define=SURCA_API=http://localhost:3000/api`
/// Si va vacía, la app sigue usando Firestore. Aquí nunca van claves.
const direccionApi = String.fromEnvironment('SURCA_API');

/// Las cuentas siguen en Firebase Authentication (se heredan de
/// [NubeFirestore]); los datos van y vienen de la API de Surca.
class NubeApi extends NubeFirestore
    implements
        NubeConPedidos,
        NubeConRepartidor,
        NubeConRevision,
        NubeConFotos,
        NubeConCalificaciones,
        NubeConEntregas {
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
  static ApiException get _sinConexion => SinConexion(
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

  /// Manda o pide una foto. Devuelve la respuesta si salió bien, o null si
  /// no hay ninguna.
  Future<http.Response?> _foto(
    String metodo,
    String ruta, [
    Uint8List? foto,
  ]) async {
    final http.Response respuesta;
    try {
      final pedido = http.Request(metodo, Uri.parse('$base$ruta'));
      final token = await _token().timeout(_espera);
      if (token != null) pedido.headers['authorization'] = 'Bearer $token';
      if (foto != null) {
        pedido.headers['content-type'] = 'application/octet-stream';
        pedido.bodyBytes = foto;
      }
      respuesta = await http.Response.fromStream(
        await _cliente.send(pedido).timeout(_espera),
      ).timeout(_espera);
    } catch (_) {
      throw _sinConexion;
    }
    if (metodo == 'GET' && respuesta.statusCode == 404) return null;
    if (respuesta.statusCode >= 300) {
      String? mensaje;
      try {
        mensaje =
            (jsonDecode(utf8.decode(respuesta.bodyBytes)) as Map)['mensaje']
                as String?;
      } catch (_) {
        // Sin explicación del servidor se avisa como falta de conexión.
      }
      throw mensaje == null ? _sinConexion : ApiException(mensaje.tr);
    }
    return respuesta;
  }

  // Los correos de la cuenta salen de la API, con el diseño de Surca. Si no
  // está configurada o no responde, los manda Firebase como antes.
  @override
  Future<void> enviarVerificacion() async {
    try {
      await _pedir('POST', '/correos/verificacion');
    } on ApiException {
      await super.enviarVerificacion();
    }
  }

  @override
  Future<void> enviarRecuperacion(String correo) async {
    try {
      await _pedir('POST', '/correos/recuperacion', cuerpo: {'correo': correo});
    } on ApiException {
      await super.enviarRecuperacion(correo);
    }
  }

  @override
  Future<Uint8List?> leerFotoPerfil() async =>
      (await _foto('GET', '/usuarios/yo/foto'))?.bodyBytes;

  @override
  Future<void> subirFotoPerfil(Uint8List foto) =>
      _foto('PUT', '/usuarios/yo/foto', foto);

  /// Completa la dirección de las fotos subidas al servidor.
  Map<String, dynamic> _conFoto(Map<String, dynamic> json) {
    final imagen = json['imagen'];
    return imagen is String && imagen.startsWith('/fotos/')
        ? {...json, 'imagen': '$base$imagen'}
        : json;
  }

  Future<List<Map<String, dynamic>>> _lista(String ruta) async =>
      ((await _pedir('GET', ruta)) as List).cast<Map<String, dynamic>>();

  /// Anota el inglés que mandó el servidor, para mostrarlo con `.tr`.
  void _anotarIngles(Map<String, dynamic> json, List<String> campos) {
    for (final campo in campos) {
      final es = json[campo], en = json['${campo}_en'];
      if (es is String && en is String && es.isNotEmpty && en.isNotEmpty) {
        contenidoTraducido[es] = en;
      }
    }
  }

  Producto _producto(Map<String, dynamic> json) {
    _anotarIngles(json, const ['nombre', 'descripcion']);
    final producto = Producto.fromJson(_conFoto(json));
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

  @override
  Future<DemandaEstimada?> leerDemanda(Producto producto) async {
    final d = await _pedir('GET', '/demanda?producto=${producto.id}&semanas=2');
    final lista = (d as Map<String, dynamic>)['productos'] as List<dynamic>;
    if (lista.isEmpty) return null;
    final p = lista.first as Map<String, dynamic>;
    return DemandaEstimada(
      producto: producto.nombre,
      imagen: producto.imagen,
      unidad: p['unidad'] as String,
      generadoEn: DateTime.parse(p['generado_en'] as String),
      aviso: d['aviso'] as String,
      semanas: [
        for (final s in p['semanas'] as List<dynamic>)
          SemanaEstimada(
            inicio: DateTime.parse(s['semana_inicio'] as String),
            cantidad: (s['cantidad'] as num).toDouble(),
          ),
      ],
    );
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

  // Repartidor

  @override
  Future<FichaRepartidor> leerRepartidor() async {
    final d = await _pedir('GET', '/repartidores/yo') as Map<String, dynamic>;
    return (
      telefono: d['telefono'] as String? ?? '',
      sector: d['sector'] as String? ?? '',
      vehiculo: d['vehiculo'] as String? ?? '',
      cilindraje: d['cilindraje'] as String? ?? '',
      placa: d['placa'] as String? ?? '',
    );
  }

  @override
  Future<RevisionRepartidor?> leerRevision() async {
    final d = await _pedir('GET', '/repartidores/yo') as Map<String, dynamic>;
    final estado = d['revision'] as String?;
    if (estado == null) return null;
    return (
      estado: estado,
      motivo: d['revision_motivo'] as String? ?? '',
      documentos: (d['documentos'] as List? ?? const []).cast<String>(),
    );
  }

  @override
  Future<void> subirDocumento(String documento, Uint8List foto) =>
      _foto('PUT', '/repartidores/yo/documentos/$documento', foto);

  /// La foto de evidencia de un repartidor, para el administrador.
  Future<Uint8List?> leerDocumento(String id, String documento) async =>
      (await _foto(
        'GET',
        '/admin/repartidores/$id/documentos/$documento',
      ))?.bodyBytes;

  @override
  Future<bool> leerDisponible() async {
    final d = await _pedir('GET', '/repartidores/yo') as Map<String, dynamic>;
    return d['disponible'] as bool? ?? true;
  }

  @override
  Future<void> cambiarDisponible(bool disponible) => _pedir(
    'PUT',
    '/repartidores/yo/disponible',
    cuerpo: {'disponible': disponible},
  );

  @override
  Future<void> guardarRepartidor(
    FichaRepartidor ficha, {
    bool? licencia,
    List<String>? turnos,
    String? cedula,
  }) => _pedir(
    'PUT',
    '/repartidores/yo',
    cuerpo: {
      'telefono': ficha.telefono,
      'sector': ficha.sector,
      'vehiculo': ficha.vehiculo,
      'cilindraje': ficha.cilindraje,
      'placa': ficha.placa,
      'licencia': ?licencia,
      'turnos': ?turnos,
      'cedula': ?cedula,
    },
  );

  // Locales

  PerfilProductor _local(Map<String, dynamic> d) {
    _anotarIngles(d, const ['historia']);
    return PerfilProductor(
      nombreLocal: d['nombre_local'] as String,
      tipo: d['tipo'] as String,
      origen: d['origen'] as String,
      historia: d['historia'] as String? ?? '',
      telefono: d['telefono'] as String? ?? '',
    );
  }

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
    String imagen = '',
  }) async {
    final datos = await _pedir(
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
        if (imagen.startsWith('assets/')) 'imagen': imagen,
      },
    ) as Map<String, dynamic>;
    if (imagen.startsWith('data:')) {
      // La foto propia se sube aparte. Si falla, repetir la publicación
      // devuelve el mismo producto y vuelve a intentarlo.
      try {
        final subida = await _foto(
          'PUT',
          '/productos/${datos['id']}/foto',
          UriData.parse(imagen).contentAsBytes(),
        );
        datos['imagen'] = (jsonDecode(subida!.body) as Map)['imagen'];
      } on ApiException catch (e) {
        throw ApiException(
          'El producto se publicó, pero la foto no subió. Toca Publicar otra vez. {0}'
              .trCon([e.mensaje]),
        );
      }
    }
    return _producto(datos);
  }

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
  Future<
    ({
      Map<String, ({double promedio, int total})> promedios,
      Map<String, int> mias,
    })
  >
  leerCalificaciones() async {
    final d = await _pedir('GET', '/calificaciones') as Map<String, dynamic>;
    List<Map<String, dynamic>> filas(String clave) =>
        (d[clave] as List).cast<Map<String, dynamic>>();
    return (
      promedios: {
        for (final f in filas('productores'))
          f['productor'] as String: (
            promedio: (f['promedio'] as num).toDouble(),
            total: f['total'] as int,
          ),
      },
      mias: {
        for (final f in filas('mias'))
          f['productor'] as String: f['estrellas'] as int,
      },
    );
  }

  @override
  Future<void> calificarPedido(String pedidoId, int estrellas) => _pedir(
    'PUT',
    '/pedidos/$pedidoId/calificacion',
    cuerpo: {'estrellas': estrellas},
  );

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
    final pedido = Pedido.fromJson(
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
    final entrega = Entregas.elegida;
    if (entrega != null) {
      // El pedido ya está hecho: si esto falla, la dirección se puede poner
      // después desde "Mis pedidos".
      try {
        await guardarEntrega(pedido.id, entrega);
      } on ApiException {
        // Nada más que hacer aquí.
      }
    }
    return pedido;
  }

  @override
  Future<({bool activo, Map<String, EntregaPedido> entregas})>
  misEntregas() async {
    final d = await _pedir('GET', '/pedidos/entregas') as Map<String, dynamic>;
    return (
      activo: d['activo'] == true,
      entregas: {
        for (final f in (d['entregas'] as List).cast<Map<String, dynamic>>())
          f['pedido_id'] as String: (
            direccion: f['direccion'] as String,
            canton: f['canton'] as String,
            telefono: f['telefono'] as String,
            repartidor: f['repartidor'] as String,
            estrellas: f['estrellas'] as int,
          ),
      },
    );
  }

  @override
  Future<void> guardarEntrega(String pedidoId, DatosEntrega datos) => _pedir(
    'PUT',
    '/pedidos/$pedidoId/entrega',
    cuerpo: {
      'direccion': datos.direccion,
      'canton': datos.canton,
      'telefono': datos.telefono,
      'pago': datos.pago,
    },
  );

  @override
  Future<void> calificarRepartidor(String pedidoId, int estrellas) => _pedir(
    'PUT',
    '/pedidos/$pedidoId/calificacion-repartidor',
    cuerpo: {'estrellas': estrellas},
  );

  static Viaje _viaje(Map<String, dynamic> v) => (
    id: v['id'] as String,
    productos: [
      for (final p in (v['productos'] as List).cast<Map<String, dynamic>>())
        (texto: p['texto'] as String, centavos: p['centavos'] as int),
    ],
    finca: v['finca'] as String,
    origen: v['origen'] as String,
    direccion: v['direccion'] as String,
    canton: v['canton'] as String,
    pago: v['pago'] as String,
    cliente: v['cliente'] as String,
    telefono: v['telefono'] as String,
    entregadoEn: DateTime.tryParse('${v['entregado_en'] ?? ''}'),
  );

  @override
  Future<Repartos?> leerRepartos() async {
    final d = await _pedir('GET', '/repartos') as Map<String, dynamic>;
    if (d['activo'] != true) return null;
    List<Viaje> lista(String clave) => [
      for (final v in (d[clave] as List).cast<Map<String, dynamic>>())
        _viaje(v),
    ];
    final actual = d['actual'] as Map<String, dynamic>?;
    return (
      disponibles: lista('disponibles'),
      actual: actual == null ? null : _viaje(actual),
      hechas: lista('hechas'),
      estrellas: (d['estrellas'] as num?)?.toDouble(),
      opiniones: d['opiniones'] as int? ?? 0,
    );
  }

  @override
  Future<void> tomarReparto(String id) => _pedir('POST', '/repartos/$id/tomar');

  @override
  Future<void> entregarReparto(String id) =>
      _pedir('POST', '/repartos/$id/entregado');

  @override
  Future<List<Pedido>> misPedidos() async => [
    for (final d in await _lista('/pedidos')) Pedido.fromJson(_conFoto(d)),
  ];

  @override
  Future<List<PedidoRecibido>> pedidosRecibidos() async => [
    for (final d in await _lista('/pedidos/recibidos'))
      (
        pedido: Pedido.fromJson(_conFoto(d)),
        comprador: d['comprador'] as String,
      ),
  ];

  @override
  Future<void> cambiarEstadoPedido(String id, EstadoPedido estado) =>
      _pedir('PATCH', '/pedidos/$id/estado', cuerpo: {'estado': estado.name});
}
