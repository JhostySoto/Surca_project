import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/nube/nube_api.dart';
import 'package:surca/models/usuario.dart';

// Datos inventados. No se llama a ningún servidor.
void main() {
  late List<http.Request> pedidos;
  late Map<String, (int, Object)> respuestas;

  NubeApi nube() => NubeApi(
    'http://api.prueba/api',
    token: () async => 'token-de-prueba',
    cliente: MockClient((pedido) async {
      pedidos.add(pedido);
      final (estado, cuerpo) =
          respuestas['${pedido.method} ${pedido.url.path}']!;
      return http.Response.bytes(utf8.encode(jsonEncode(cuerpo)), estado);
    }),
  );

  Map<String, Object?> producto({
    String nombre = 'Mango',
    int precio = 50,
    int quedan = 40,
  }) => {
    'id': 'p1',
    'nombre': nombre,
    'categoria': 'frutas',
    'productor': 'Local de prueba',
    'productor_id': 'u1',
    'precio_centavos': precio,
    'unidad': 'unidad',
    'descripcion': '',
    'imagen': '',
    'cantidad_disponible': quedan,
    'otra_presentacion': {
      'id': 'p2',
      'unidad': 'libra',
      'precio_centavos': 60,
      'cantidad_disponible': 30,
    },
  };

  const pedido = {
    'id': 'o1',
    'producto': 'Mango',
    'imagen': '',
    'cantidad': 2,
    'unidad': 'libra',
    'precio_unitario_centavos': 60,
    'total_centavos': 120,
    'estado': 'enviado',
    'creado_en': '2026-12-07T10:00:00.000Z',
  };

  setUp(() {
    pedidos = [];
    respuestas = {};
  });

  test('envía el token y entiende el perfil', () async {
    respuestas['GET /api/usuarios/yo'] = (
      200,
      {'nombre': 'Ana', 'correo': 'ana@prueba.ec', 'rol': 'comprador'},
    );
    final usuario = await nube().leerUsuario('uid');
    expect(usuario!.rol, Rol.comprador);
    expect(pedidos.single.headers['authorization'], 'Bearer token-de-prueba');
  });

  test('sin perfil devuelve null y un error trae su mensaje', () async {
    respuestas['GET /api/usuarios/yo'] = (404, {'mensaje': 'Sin perfil'});
    expect(await nube().leerUsuario('uid'), isNull);

    respuestas['GET /api/pedidos'] = (403, {'mensaje': 'Verifica tu correo.'});
    await expectLater(
      nube().misPedidos(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          'Verifica tu correo.',
        ),
      ),
    );
  });

  test('el pedido de la segunda presentación usa su propio id', () async {
    respuestas['GET /api/productos'] = (200, [producto()]);
    respuestas['POST /api/pedidos'] = (201, pedido);
    final api = nube();
    final catalogo = await api.productos();
    final porLibra = catalogo.single.producto.opciones.firstWhere(
      (o) => o.unidad == 'libra',
    );
    await api.crearPedido(
      producto: porLibra,
      cantidad: 2,
      claveIdempotencia: 'clave-prueba-1',
    );
    final cuerpo = jsonDecode(pedidos.last.body) as Map<String, dynamic>;
    expect(cuerpo['producto_id'], 'p2');
    expect(cuerpo['precio_unitario_centavos'], 60);
    expect(cuerpo['clave_idempotencia'], 'clave-prueba-1');
  });

  test('al editar solo envía lo que cambió y lo que se veía', () async {
    respuestas['GET /api/mis-productos'] = (200, [producto()]);
    respuestas['PATCH /api/productos/p1'] = (200, producto());
    respuestas['POST /api/productos/p1/disponibilidad'] = (200, producto());
    final api = nube();
    final actual = (await api.misProductos()).single;
    await api.cambiarProducto(
      actual.copyWith(precioCentavos: 55, cantidadDisponible: 25),
    );

    final cambios = pedidos.where((p) => p.method != 'GET').toList();
    expect(cambios.map((p) => '${p.method} ${p.url.path}'), [
      'PATCH /api/productos/p1',
      'POST /api/productos/p1/disponibilidad',
    ]);
    expect(jsonDecode(cambios.first.body), {'precio_centavos': 55});
    expect(jsonDecode(cambios.last.body), {
      'disponible_visto': 40,
      'disponible_nuevo': 25,
    });
  });
}
