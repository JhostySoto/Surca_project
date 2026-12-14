import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/almacen_productores.dart';
import 'package:surca/data/almacen_productos.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/nube/nube.dart';
import 'package:surca/data/nube/nube_memoria.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';
import 'package:surca/models/perfil_productor.dart';
import 'package:surca/models/producto.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/catalogo_screen.dart';
import 'package:surca/screens/pedidos_screen.dart';

import 'ayudas.dart';

void main() {
  late NubeMemoria nube;
  final cuentas = ServicioCuentas.instancia;

  setUp(() {
    cuentas.limpiar();
    AlmacenProductos.instancia.limpiar();
    nube = NubeMemoria();
    Nube.instancia = nube;
  });
  tearDown(cuentas.limpiar);

  Future<Usuario> registrarLuis(Rol rol) => cuentas.registrar(
    nombre: 'Luis Prueba',
    correo: 'luis@surca.test',
    contrasena: 'claveprueba1',
    rol: rol,
  );

  PerfilProductor local(String nombre) =>
      PerfilProductor(nombreLocal: nombre, tipo: 'Huerto', origen: 'Loja');

  test('si falla guardar el perfil, registrarse otra vez lo termina', () async {
    nube.fallaAlGuardarUsuario = true;
    await expectLater(
      registrarLuis(Rol.comprador),
      throwsA(isA<ApiException>()),
    );
    await expectLater(
      cuentas.iniciarSesion('luis@surca.test', 'claveprueba1'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          contains('Crear cuenta'),
        ),
      ),
    );

    nube.fallaAlGuardarUsuario = false;
    await registrarLuis(Rol.comprador);
    cuentas.usuarioActual = null;
    final usuario = await cuentas.iniciarSesion(
      'luis@surca.test',
      'claveprueba1',
    );
    expect(usuario.nombre, 'Luis Prueba');
  });

  test('una cuenta completa no se puede registrar otra vez', () async {
    await registrarLuis(Rol.comprador);
    cuentas.cerrarSesion();
    await expectLater(
      registrarLuis(Rol.productor),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          contains('ya está registrado'),
        ),
      ),
    );
    expect(cuentas.usuarioActual, isNull);
  });

  test('al cambiar el nombre del local sus productos lo siguen', () async {
    final api = ApiSimulada(demora: Duration.zero);
    await registrarLuis(Rol.productor);
    await cuentas.guardarPerfilProductor(local('Huerto Uno'));
    await api.publicarProducto(
      nombre: 'Zanahoria',
      categoria: Categoria.hortalizas,
      precioCentavos: 100,
      unidad: 'libra',
      cantidad: 5,
      descripcion: '',
      imagen: '',
      claveIdempotencia: 'k1',
    );
    await cuentas.guardarPerfilProductor(local('Huerto Dos'));
    final mios = await api.obtenerMisProductos();
    expect(mios.single.productor, 'Huerto Dos');
    final catalogo = await api.obtenerProductos();
    expect(catalogo.where((p) => p.productor == 'Huerto Uno'), isEmpty);
  });

  test('la sesión se recupera al abrir la app otra vez', () async {
    await registrarLuis(Rol.productor);
    await cuentas.guardarPerfilProductor(local('Huerto Uno'));
    nube.verificarTodos();
    // La app se cerró: la memoria queda vacía y la nube conserva la sesión.
    cuentas.usuarioActual = null;
    AlmacenProductores.instancia.limpiar();
    await cuentas.preparar(Future<void>.value());
    expect(cuentas.usuarioActual?.correo, 'luis@surca.test');
    expect(cuentas.correoPendiente, isFalse);
    expect(cuentas.perfilProductor?.nombreLocal, 'Huerto Uno');
  });

  testWidgets('con sesión guardada, Iniciar entra directo', (tester) async {
    await tester.runAsync(() async {
      await registrarLuis(Rol.comprador);
      nube.verificarTodos();
      cuentas.usuarioActual = null;
      await cuentas.preparar(Future<void>.value());
    });
    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    await tester.tap(find.text('Iniciar sesión').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(CatalogoScreen), findsOneWidget);
  });

  test('recuperar la contraseña pide el correo a la nube', () async {
    await cuentas.pedirRecuperacion(' Luis@Surca.test ');
    expect(nube.recuperaciones, ['luis@surca.test']);
  });

  test('sin servidor no se registra nada en memoria', () async {
    Nube.instancia = null;
    cuentas.sinServidor = true;
    await expectLater(
      registrarLuis(Rol.comprador),
      throwsA(isA<ApiException>()),
    );
    expect(cuentas.usuarioActual, isNull);
  });

  testWidgets('Mis pedidos usa la API de la pantalla anterior', (tester) async {
    Nube.instancia = null;
    await tester.runAsync(
      () => cuentas.iniciarSesion('comprador@surca.test', 'SurcaComprador1'),
    );
    final api = ApiSimulada(demora: Duration.zero, modo: ModoSimulado.vacio);
    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(PedidosScreen.ruta, arguments: api);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Aún no tienes pedidos'), findsOneWidget);
  });
}
