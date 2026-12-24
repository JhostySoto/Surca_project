import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/cuentas_prueba.dart';
import 'package:surca/data/nube/nube.dart';
import 'package:surca/data/nube/nube_api.dart';
import 'package:surca/data/nube/nube_memoria.dart';
import 'package:surca/data/reparto_en_nube.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/registro_repartidor_screen.dart';
import 'package:surca/screens/repartidor_screen.dart';
import 'package:surca/widgets/repartidor/perfil_repartidor.dart';
import 'package:surca/widgets/repartidor/vehiculo_repartidor.dart';

/// Nube en memoria que también guarda repartidores.
class _NubeReparto extends NubeMemoria implements NubeConRepartidor {
  FichaRepartidor ficha = (
    telefono: '',
    sector: '',
    vehiculo: '',
    cilindraje: '',
    placa: '',
  );
  List<String>? turnos;
  bool disponible = true;

  @override
  Future<bool> leerDisponible() async => disponible;

  @override
  Future<void> cambiarDisponible(bool valor) async => disponible = valor;

  @override
  Future<FichaRepartidor> leerRepartidor() async => ficha;

  @override
  Future<void> guardarRepartidor(
    FichaRepartidor nueva, {
    bool? licencia,
    List<String>? turnos,
  }) async {
    ficha = nueva;
    this.turnos = turnos ?? this.turnos;
  }
}

void main() {
  late _NubeReparto nube;

  setUp(() {
    Nube.instancia = nube = _NubeReparto();
    ServicioCuentas.instancia.usuarioActual = null;
  });

  tearDown(() {
    Nube.instancia = null;
    ServicioCuentas.instancia.usuarioActual = null;
    AlmacenRepartidor.reiniciar();
    AlmacenVehiculo.cambios.value = {};
  });

  // Datos inventados solo para la prueba.
  const nombre = 'Repartidor Prueba';

  test('queda inactivo al cerrar sesión y activo al volver a entrar', () async {
    final cuentas = ServicioCuentas.instancia;
    const correo = 'entra@example.com';
    const clave = 'ClaveDePrueba1';
    await cuentas.registrar(
      nombre: nombre,
      correo: correo,
      contrasena: clave,
      rol: Rol.repartidor,
    );
    cuentas.cerrarSesion();
    await pumpEventQueue();
    expect(nube.disponible, isFalse);

    await cuentas.iniciarSesion(correo, clave);
    expect(nube.disponible, isTrue);
  });

  test('sin sesión en la nube no consulta y pide ingresar', () async {
    var avisos = 0;
    NubeApi.alVencer = () => avisos++;
    addTearDown(() => NubeApi.alVencer = null);
    ServicioCuentas.instancia.usuarioActual = const Usuario(
      nombre: nombre,
      correo: 'reparto@example.com',
      rol: Rol.repartidor,
    );
    await cargarFicha(nombre);
    expect(avisos, 1);
  });

  testWidgets('pedir ingreso al abrir la pantalla no rompe la navegación', (
    tester,
  ) async {
    final navegador = GlobalKey<NavigatorState>();
    NubeApi.alVencer = () => navegador.currentState!.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const Text('Bienvenida')),
      (_) => false,
    );
    addTearDown(() => NubeApi.alVencer = null);
    ServicioCuentas.instancia.usuarioActual = const Usuario(
      nombre: nombre,
      correo: 'reparto@example.com',
      rol: Rol.repartidor,
    );
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navegador,
        home: const RepartidorScreen(nombre: nombre),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bienvenida'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('la cuenta de prueba no consulta la base ni pide ingresar', () async {
    var avisos = 0;
    NubeApi.alVencer = () => avisos++;
    addTearDown(() => NubeApi.alVencer = null);
    final prueba = cuentasPrueba.firstWhere(
      (c) => c.usuario.rol == Rol.repartidor,
    );
    ServicioCuentas.instancia.usuarioActual = prueba.usuario;
    await cargarFicha(prueba.usuario.nombre);
    await guardarFicha(
      prueba.usuario.nombre,
      vehiculo: (tipo: 'Moto', cilindraje: '125', placa: 'AB123C'),
    );
    expect(avisos, 0);
    expect(nube.ficha.placa, '');
  });

  test('lo editado se guarda en la base y se vuelve a leer', () async {
    await ServicioCuentas(demora: Duration.zero).registrar(
      nombre: nombre,
      correo: 'reparto@example.com',
      contrasena: 'clave-de-prueba',
      rol: Rol.repartidor,
    );
    ServicioCuentas.instancia.usuarioActual = const Usuario(
      nombre: nombre,
      correo: 'reparto@example.com',
      rol: Rol.repartidor,
    );

    await guardarFicha(
      nombre,
      vehiculo: (tipo: 'Moto', cilindraje: '125', placa: 'AB123C'),
    );
    await guardarFicha(
      nombre,
      datos: (
        nombre: nombre,
        celular: '0900000000',
        sector: 'Sucre',
        foto: null,
      ),
    );
    expect(nube.ficha.placa, 'AB123C');
    expect(nube.ficha.telefono, '0900000000');

    AlmacenRepartidor.reiniciar();
    AlmacenVehiculo.cambios.value = {};
    await cargarFicha(nombre);
    expect(AlmacenRepartidor.de(nombre).sector, 'Sucre');
    expect(AlmacenVehiculo.de(nombre).tipo, 'Moto');
  });

  testWidgets('con servidor el registro pide contraseña', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: RegistroRepartidorScreen()),
    );
    expect(find.byKey(const Key('repartidor_contrasena')), findsOneWidget);
  });
}
