import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:surca/data/fotos.dart';
import 'package:surca/data/nube/nube_api.dart';
import 'package:surca/models/producto.dart';

void main() {
  test('la foto propia se sube después de publicar', () async {
    final pedidos = <String>[];
    Uint8List? subida;
    final nube = NubeApi(
      'http://api.prueba/api',
      token: () async => 'token-de-prueba',
      cliente: MockClient((pedido) async {
        pedidos.add('${pedido.method} ${pedido.url.path}');
        if (pedido.method == 'PUT') {
          subida = pedido.bodyBytes;
          return http.Response(jsonEncode({'imagen': '/fotos/abc'}), 200);
        }
        // Producto inventado para la prueba.
        return http.Response(
          jsonEncode({
            'id': 'p1',
            'nombre': 'Haba',
            'categoria': 'otros',
            'productor': 'Finca simulada',
            'precio_centavos': 60,
            'unidad': 'libra',
            'descripcion': '',
            'imagen': '',
            'cantidad_disponible': 5,
          }),
          201,
        );
      }),
    );
    final bytes = Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);
    final producto = await nube.publicarProducto(
      nombre: 'Haba',
      categoria: Categoria.otros,
      precioCentavos: 60,
      unidad: 'libra',
      cantidad: 5,
      descripcion: '',
      imagen: fotoComoTexto(bytes),
      claveIdempotencia: 'clave-de-prueba',
    );
    expect(pedidos, ['POST /api/productos', 'PUT /api/productos/p1/foto']);
    expect(subida, bytes);
    expect(producto.imagen, 'http://api.prueba/api/fotos/abc');
  });
}
