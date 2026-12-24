import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/google/proveedor_google.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/usuario.dart';

import 'ayudas.dart';

class _GoogleFalso implements ProveedorGoogle {
  _GoogleFalso(this.cuenta);

  final CuentaGoogle? cuenta;
  var salidas = 0;

  @override
  bool get disponible => true;

  @override
  Future<CuentaGoogle?> entrar() async => cuenta;

  @override
  Future<void> salir() async => salidas++;
}

void main() {
  setUp(ServicioCuentas.instancia.limpiar);
  tearDown(() => ProveedorGoogle.instancia = _Apagado());

  final boton = find.byKey(const Key('boton_google'));

  testWidgets('sin Google configurado no aparece el botón', (tester) async {
    ProveedorGoogle.instancia = _Apagado();
    await abrirIngreso(tester);
    expect(boton, findsNothing);
  });

  for (final (donde, medida) in const [
    ('el teléfono', Size(360, 900)),
    ('la web', Size(1280, 720)),
  ]) {
    testWidgets('en $donde el registro no ofrece Google', (tester) async {
      tester.view.physicalSize = medida;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      ProveedorGoogle.instancia = _GoogleFalso(null);
      await abrirIngreso(tester);
      expect(boton, findsOneWidget);
      await tester.tap(find.text('Crear cuenta').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('campo_nombre')), findsOneWidget);
      expect(boton, findsNothing);
    });
  }

  testWidgets('en la web el cuadro de cuenta nueva queda centrado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1534, 872);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ProveedorGoogle.instancia = _GoogleFalso(
      const CuentaGoogle(nombre: 'Ana Prueba', correo: 'ana@surca.test'),
    );
    await abrirIngreso(tester);
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pump(const Duration(milliseconds: 600));

    final cuadro = find
        .descendant(of: find.byType(Dialog), matching: find.byType(Material))
        .first;
    expect(tester.getSize(cuadro).width, 520);
    expect(tester.getCenter(cuadro), const Offset(767, 436));
  });

  testWidgets('una cuenta nueva elige el tipo y acepta el aviso', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ProveedorGoogle.instancia = _GoogleFalso(
      const CuentaGoogle(nombre: 'Ana Prueba', correo: 'Ana@Surca.test'),
    );
    await abrirIngreso(tester);
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Crea tu cuenta'), findsOneWidget);
    // Sin aceptar el aviso no se puede crear.
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Crear cuenta'),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Productor'));
    for (final clave in [
      'acepta_terminos_google',
      'acepta_privacidad_google',
    ]) {
      final casilla = find.descendant(
        of: find.byKey(Key(clave)),
        matching: find.byType(Checkbox),
      );
      await tester.ensureVisible(casilla);
      await tester.pump();
      await tester.tap(casilla);
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.widgetWithText(FilledButton, 'Crear cuenta'));
    await pasarEntrada(tester);

    final usuario = ServicioCuentas.instancia.usuarioActual!;
    expect(usuario.correo, 'ana@surca.test');
    expect(usuario.rol.etiqueta, 'Productor');
    await llenarDatosProductor(tester);
    expect(find.text('Mi catálogo'), findsOneWidget);
  });

  testWidgets('quien ya tiene cuenta entra directo', (tester) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ServicioCuentas.instancia.registrarConGoogle(
      const CuentaGoogle(nombre: 'Luis', correo: 'luis@surca.test'),
      Rol.comprador,
    );
    ServicioCuentas.instancia.cerrarSesion();
    ProveedorGoogle.instancia = _GoogleFalso(
      const CuentaGoogle(nombre: 'Luis', correo: 'luis@surca.test'),
    );
    await abrirIngreso(tester);
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pumpAndSettle();
    await pasarEntrada(tester);

    expect(find.text('Crea tu cuenta'), findsNothing);
    expect(find.text('Fresco de Loja'), findsOneWidget);
  });

  testWidgets('cerrar la ventana de Google no crea ni abre nada', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    ProveedorGoogle.instancia = _GoogleFalso(null);
    await abrirIngreso(tester);
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pumpAndSettle();
    expect(ServicioCuentas.instancia.usuarioActual, isNull);
    expect(find.text('Crea tu cuenta'), findsNothing);
    expect(boton, findsOneWidget);
  });

  test('una cuenta de Google no entra con contraseña', () async {
    ServicioCuentas.instancia.registrarConGoogle(
      const CuentaGoogle(nombre: 'Rosa', correo: 'rosa@surca.test'),
      Rol.comprador,
    );
    expect(
      () => ServicioCuentas.instancia.iniciarSesion('rosa@surca.test', ''),
      throwsA(isA<Exception>()),
    );
  });
}

class _Apagado implements ProveedorGoogle {
  @override
  bool get disponible => false;

  @override
  Future<CuentaGoogle?> entrar() async => null;

  @override
  Future<void> salir() async {}
}
