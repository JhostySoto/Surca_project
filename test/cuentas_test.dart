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
    expect(find.text('Mi catálogo'), findsOneWidget);
  });

  testWidgets('una contraseña corta se rechaza', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester, contrasena: '1234567');
    expect(find.text('La contraseña necesita al menos 8 caracteres'), findsOneWidget);
    expect(ServicioCuentas.instancia.usuarioActual, isNull);
  });

  testWidgets('sin aceptar el aviso de datos no se crea la cuenta', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester, aceptar: false);
    expect(find.text('Acepta el aviso de datos personales para continuar.'), findsOneWidget);
    expect(ServicioCuentas.instancia.usuarioActual, isNull);
  });

  testWidgets('un correo repetido avisa y no crea otra cuenta', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester);
    await cerrarSesion(tester);
    await tester.tap(find.text('Iniciar'));
    await tester.pumpAndSettle();
    await registrar(tester);
    expect(find.text('Ese correo ya está registrado. Inicia sesión.'), findsOneWidget);
  });

  testWidgets('iniciar sesión funciona y una clave mala no entra', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester);
    await cerrarSesion(tester);
    await tester.tap(find.text('Iniciar'));
    await tester.pumpAndSettle();

    await ingresar(tester, contrasena: 'otraclave99');
    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);

    await ingresar(tester);
    expect(find.text('Fresco de Loja'), findsOneWidget);
  });

  testWidgets('las cuentas de prueba entran según su tipo', (tester) async {
    for (final cuenta in cuentasPrueba) {
      final usuario = await tester.runAsync(() => ServicioCuentas.instancia
          .iniciarSesion(cuenta.usuario.correo, cuenta.contrasena));
      expect(usuario?.rol, cuenta.usuario.rol);
    }
  });

  testWidgets('la app sigue abriendo en la bienvenida', (tester) async {
    await tester.pumpWidget(const SurcaApp());
    await tester.pumpAndSettle();
    expect(find.text('Iniciar'), findsOneWidget);
  });
}
