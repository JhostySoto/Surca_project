import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/cuentas_prueba.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';

import 'ayudas.dart';

void main() {
  setUp(ServicioCuentas.instancia.limpiar);

  testWidgets('registrar un productor lleva a su catálogo', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester, rol: Rol.productor);
    await llenarDatosProductor(tester);
    expect(find.text('Mi catálogo'), findsOneWidget);
  });

  testWidgets('una contraseña corta se rechaza', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester, contrasena: '1234567');
    expect(
      find.text('La contraseña necesita al menos 8 caracteres'),
      findsOneWidget,
    );
    expect(ServicioCuentas.instancia.usuarioActual, isNull);
  });

  testWidgets('sin aceptar el aviso de datos no se crea la cuenta', (
    tester,
  ) async {
    await abrirIngreso(tester);
    await registrar(tester, aceptar: false);
    expect(
      find.text(
        'Acepta los términos y la política de privacidad para continuar.',
      ),
      findsOneWidget,
    );
    expect(ServicioCuentas.instancia.usuarioActual, isNull);
  });

  testWidgets('un correo repetido no crea otra cuenta ni dice que existe', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester);
    await cerrarSesion(tester);
    await tester.tap(find.text('Iniciar sesión').first);
    await tester.pumpAndSettle();
    await registrar(tester);
    // Sin ningún aviso, y sigue en el formulario.
    expect(find.textContaining('registrado'), findsNothing);
    expect(find.textContaining('No pudimos'), findsNothing);
    expect(find.byKey(const Key('campo_correo')), findsOneWidget);
    expect(ServicioCuentas.instancia.usuarioActual, isNull);
  });

  testWidgets('iniciar sesión funciona y una clave mala no entra', (
    tester,
  ) async {
    await abrirIngreso(tester);
    await registrar(tester);
    await cerrarSesion(tester);
    await tester.tap(find.text('Iniciar sesión').first);
    await tester.pumpAndSettle();

    await ingresar(tester, contrasena: 'otraclave99');
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);

    await ingresar(tester);
    expect(find.text('Fresco de Loja'), findsOneWidget);
  });

  testWidgets('las cuentas de prueba entran según su tipo', (tester) async {
    for (final cuenta in cuentasPrueba) {
      final usuario = await tester.runAsync(
        () => ServicioCuentas.instancia.iniciarSesion(
          cuenta.usuario.correo,
          cuenta.contrasena,
        ),
      );
      expect(usuario?.rol, cuenta.usuario.rol);
    }
  });

  testWidgets(
    'olvidaste tu contraseña pide el correo y avisa que es demostración',
    (tester) async {
      await abrirIngreso(tester);
      await tester.enterText(find.byKey(const Key('campo_correo')), 'prueba');
      await tester.tap(find.text('¿Olvidaste tu contraseña?'));
      await tester.pumpAndSettle();
      expect(find.text('Recuperar contraseña'), findsOneWidget);

      // Lo que ya estaba escrito pasa a la ventana y se revisa.
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();
      expect(find.text('Solicitud recibida'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('campo_recuperar')),
        'nadie@surca.test',
      );
      await tester.tap(find.text('Enviar'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Solicitud recibida'), findsOneWidget);
      expect(
        find.textContaining('todavía no se envían correos'),
        findsOneWidget,
      );

      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      expect(find.text('Entrar'), findsOneWidget);
    },
  );

  testWidgets('la app sigue abriendo en la bienvenida', (tester) async {
    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
