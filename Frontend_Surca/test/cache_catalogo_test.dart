import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:surca/data/cache_catalogo.dart';
import 'package:surca/models/perfil_productor.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/models/usuario.dart';

// Todo lo de abajo es inventado.
const _tomate = Producto(
  id: 'p1',
  nombre: 'Tomate (simulado)',
  categoria: Categoria.hortalizas,
  productor: 'Finca de prueba',
  precioCentavos: 60,
  unidad: 'libra',
  descripcion: 'Dato simulado',
  imagen: '',
  cantidadDisponible: 10,
  otraPresentacion: (
    unidad: 'arroba',
    precioCentavos: 1200,
    cantidadDisponible: 2,
  ),
);

const _local = PerfilProductor(
  nombreLocal: 'Finca de prueba',
  tipo: 'Finca',
  origen: 'Loja',
  esSimulado: true,
);

void main() {
  sqfliteFfiInit();
  late CacheCatalogo cache;

  setUp(() {
    cache = CacheCatalogo(
      fabrica: databaseFactoryFfi,
      archivo: inMemoryDatabasePath,
    );
  });
  tearDown(() => cache.cerrar());

  test('sin nada guardado no hay copia', () async {
    expect(await cache.leer(), isNull);
  });

  test(
    'guarda el catálogo y los locales, y reemplaza la copia anterior',
    () async {
      final fecha = DateTime(2026, 12, 29, 10, 30);
      await cache.guardar(
        [_tomate],
        [(uid: 'u1', perfil: _local)],
        fecha: fecha,
      );
      var copia = (await cache.leer())!;
      expect(copia.fecha, fecha);
      expect(copia.productos.single.toJson(), _tomate.toJson());
      expect(copia.locales.single.uid, 'u1');
      expect(copia.locales.single.perfil.origen, 'Loja');

      await cache.guardar([], []);
      copia = (await cache.leer())!;
      expect(copia.productos, isEmpty);
      expect(copia.locales, isEmpty);
    },
  );

  test('la sesión guardada es solo de su cuenta y se borra al salir', () async {
    await cache.guardarSesion(
      'u1',
      const Usuario(
        nombre: 'Persona simulada',
        correo: 'persona@surca.test',
        rol: Rol.comprador,
      ),
    );
    expect((await cache.leerSesion('u1'))!.rol, Rol.comprador);
    expect(await cache.leerSesion('otra'), isNull);
    await cache.borrarSesion();
    expect(await cache.leerSesion('u1'), isNull);
  });
}
