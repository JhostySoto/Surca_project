import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/cache_catalogo.dart';
import 'package:surca/data/nube/nube.dart';
import 'package:surca/data/nube/nube_api.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/usuario.dart';

/// La API de verdad con la red de mentira, sin Firebase. Datos inventados.
class _Nube extends NubeApi {
  _Nube(Future<http.Response> Function(http.Request) servidor)
    : super(
        'http://surca.test/api',
        cliente: MockClient(servidor),
        token: () async => 't',
      );

  bool sinRed = false;

  @override
  String? get uid => 'u1';

  @override
  Future<String?> sesionGuardada() async => 'u1';

  @override
  Future<Usuario?> leerUsuario(String uid) async =>
      throw const SinConexion('sin red');
}

void main() {
  sqfliteFfiInit();
  var sinRed = false;
  late _Nube nube;

  setUp(() {
    ServicioCuentas.instancia.limpiar();
    sinRed = false;
    CacheCatalogo.instancia = CacheCatalogo(
      fabrica: databaseFactoryFfi,
      archivo: inMemoryDatabasePath,
    );
    nube = _Nube((pedido) async {
      if (sinRed) throw http.ClientException('sin red');
      final datos = pedido.url.path.endsWith('/productos')
          ? [
              {
                'id': 'p1',
                'productor_id': 'l1',
                'nombre': 'Tomate (simulado)',
                'categoria': 'hortalizas',
                'productor': 'Finca de prueba',
                'precio_centavos': 60,
                'unidad': 'libra',
                'descripcion': '',
                'imagen': '',
                'cantidad_disponible': 5,
              },
            ]
          : <Object>[];
      return http.Response(jsonEncode(datos), 200);
    });
    Nube.instancia = nube;
  });

  tearDown(() async {
    await CacheCatalogo.instancia?.cerrar();
    CacheCatalogo.instancia = null;
    ServicioCuentas.instancia.limpiar();
  });

  test('sin red muestra la última copia y lo avisa', () async {
    final api = ApiSimulada();
    expect((await api.obtenerProductos()).single.id, 'p1');
    expect(api.copiaDesde.value, isNull);

    sinRed = true;
    expect((await api.obtenerProductos()).single.nombre, 'Tomate (simulado)');
    expect(api.copiaDesde.value, isNotNull);

    sinRed = false;
    await api.obtenerProductos();
    expect(api.copiaDesde.value, isNull);
  });

  test('sin red y sin copia se ve el error de siempre', () async {
    sinRed = true;
    await expectLater(
      ApiSimulada().obtenerProductos(),
      throwsA(isA<SinConexion>()),
    );
  });

  test('sin red se abre la sesión guardada', () async {
    await CacheCatalogo.instancia!.guardarSesion(
      'u1',
      const Usuario(
        nombre: 'Persona simulada',
        correo: 'persona@surca.test',
        rol: Rol.comprador,
      ),
    );
    final usuario = await ServicioCuentas.instancia.restaurarSesion();
    expect(usuario?.rol, Rol.comprador);
  });
}
