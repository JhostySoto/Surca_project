import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_productores.dart';
import 'package:surca/data/almacen_productos.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/google/proveedor_google.dart';
import 'package:surca/data/nube/nube.dart';
import 'package:surca/data/nube/nube_memoria.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/perfil_productor.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/models/usuario.dart';

class _GoogleDeNube implements ProveedorGoogle {
  _GoogleDeNube(this.nube);
  final NubeMemoria nube;
  @override
  bool get disponible => true;
  @override
  Future<CuentaGoogle?> entrar() async => CuentaGoogle(
    nombre: 'Ana Prueba',
    correo: 'ana@surca.test',
    uid: nube.entrarComoGoogle('ana@surca.test'),
  );
  @override
  Future<void> salir() async {}
}

void main() {
  late NubeMemoria nube;

  setUp(() {
    ServicioCuentas.instancia.limpiar();
    AlmacenProductos.instancia.limpiar();
    nube = NubeMemoria();
    Nube.instancia = nube;
  });
  tearDown(() => Nube.instancia = null);

  // Un servicio nuevo, como al abrir la app otra vez: sin nada en memoria.
  ServicioCuentas servicioNuevo() => ServicioCuentas(demora: Duration.zero);

  const perfil = PerfilProductor(
    nombreLocal: 'Huerto Nube',
    tipo: 'Huerto',
    origen: 'Sector San Lucas',
  );

  test('la cuenta con correo sigue ahí al abrir la app otra vez', () async {
    await ServicioCuentas.instancia.registrar(
      nombre: 'Luis Prueba',
      correo: 'Luis@Surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.comprador,
    );
    final otra = servicioNuevo();
    final usuario = await otra.iniciarSesion('luis@surca.test', 'claveprueba1');
    expect(usuario.nombre, 'Luis Prueba');
    expect(usuario.rol, Rol.comprador);
    await expectLater(
      otra.iniciarSesion('luis@surca.test', 'otraclave'),
      throwsA(isA<ApiException>()),
    );
  });

  test('un correo repetido en la nube avisa', () async {
    await ServicioCuentas.instancia.registrar(
      nombre: 'Luis',
      correo: 'luis@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.comprador,
    );
    await expectLater(
      servicioNuevo().registrar(
        nombre: 'Otro',
        correo: 'luis@surca.test',
        contrasena: 'claveprueba2',
        rol: Rol.comprador,
      ),
      throwsA(isA<ApiException>()),
    );
  });

  test('el local del productor vuelve al iniciar sesión', () async {
    final servicio = ServicioCuentas.instancia;
    await servicio.registrar(
      nombre: 'Rosa Prueba',
      correo: 'rosa@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.productor,
    );
    await servicio.guardarPerfilProductor(perfil);
    expect((await nube.perfiles()).single.perfil.nombreLocal, 'Huerto Nube');

    // Se borra lo que había en memoria y se vuelve a entrar.
    AlmacenProductores.instancia.limpiar();
    await servicioNuevo().iniciarSesion('rosa@surca.test', 'claveprueba1');
    expect(
      AlmacenProductores.instancia.de('rosa@surca.test')?.nombreLocal,
      'Huerto Nube',
    );
  });

  test('un local no puede repetir el nombre de otro productor', () async {
    final servicio = ServicioCuentas.instancia;
    await servicio.registrar(
      nombre: 'Rosa',
      correo: 'rosa@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.productor,
    );
    await servicio.guardarPerfilProductor(perfil);
    servicio.cerrarSesion();

    await servicio.registrar(
      nombre: 'Pedro',
      correo: 'pedro@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.productor,
    );
    await expectLater(
      servicio.guardarPerfilProductor(perfil),
      throwsA(isA<ApiException>()),
    );
  });

  test('lo que publica un productor lo ve otra persona', () async {
    final servicio = ServicioCuentas.instancia;
    final api = ApiSimulada(demora: Duration.zero);
    await servicio.registrar(
      nombre: 'Rosa',
      correo: 'rosa@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.productor,
    );
    await servicio.guardarPerfilProductor(perfil);
    await api.publicarProducto(
      nombre: 'Zanahoria',
      categoria: Categoria.hortalizas,
      precioCentavos: 125,
      unidad: 'libra',
      cantidad: 20,
      descripcion: '',
      imagen: '',
      claveIdempotencia: 'k1',
    );
    // Reintentar con la misma clave no la duplica.
    await api.publicarProducto(
      nombre: 'Zanahoria',
      categoria: Categoria.hortalizas,
      precioCentavos: 125,
      unidad: 'libra',
      cantidad: 20,
      descripcion: '',
      imagen: '',
      claveIdempotencia: 'k1',
    );
    expect((await api.obtenerMisProductos()).map((p) => p.nombre), [
      'Zanahoria',
    ]);
    servicio.cerrarSesion();

    // Un comprador, desde otro teléfono.
    AlmacenProductores.instancia.limpiar();
    await servicio.registrar(
      nombre: 'Ana',
      correo: 'ana@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.comprador,
    );
    final catalogo = await api.obtenerProductos();
    expect(catalogo.first.nombre, 'Zanahoria');
    expect(catalogo.first.productor, 'Huerto Nube');
    expect(catalogo.where((p) => p.nombre == 'Zanahoria'), hasLength(1));
    expect(
      AlmacenProductores.instancia.porNombre('Huerto Nube')?.origen,
      'Sector San Lucas',
    );
    expect(await api.obtenerMisProductos(), isEmpty);
  });

  test('sin conexión se avisa y no se guarda nada', () async {
    nube.sinConexion = true;
    await expectLater(
      ServicioCuentas.instancia.registrar(
        nombre: 'Luis',
        correo: 'luis@surca.test',
        contrasena: 'claveprueba1',
        rol: Rol.comprador,
      ),
      throwsA(isA<ApiException>()),
    );
    expect(ServicioCuentas.instancia.usuarioActual, isNull);
  });

  test('Google: la primera vez es nueva y la siguiente ya existe', () async {
    ProveedorGoogle.instancia = _GoogleDeNube(nube);
    addTearDown(() => ProveedorGoogle.instancia = const GoogleSimulado());
    final primera = await ServicioCuentas.instancia.entrarConGoogle();
    expect(primera!.usuario, isNull);
    await ServicioCuentas.instancia.registrarConGoogle(
      primera.nueva!,
      Rol.productor,
    );

    final segunda = await servicioNuevo().entrarConGoogle();
    expect(segunda!.usuario?.rol, Rol.productor);
    expect(segunda.usuario?.correo, 'ana@surca.test');
  });
}
