import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/nube/nube.dart';
import 'package:surca/data/nube/nube_memoria.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/usuario.dart';

import 'ayudas.dart';

Future<void> tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

void main() {
  late NubeMemoria nube;

  setUp(() {
    ServicioCuentas.instancia.limpiar();
    nube = NubeMemoria();
    Nube.instancia = nube;
  });
  tearDown(() => Nube.instancia = null);

  test(
    'al registrarse con correo se envía el enlace y queda pendiente',
    () async {
      await ServicioCuentas.instancia.registrar(
        nombre: 'Luis',
        correo: 'luis@surca.test',
        contrasena: 'claveprueba1',
        rol: Rol.comprador,
      );
      expect(nube.enviados, 1);
      expect(ServicioCuentas.instancia.correoPendiente, isTrue);
      expect(await ServicioCuentas.instancia.comprobarVerificacion(), isFalse);

      nube.verificarTodos();
      expect(await ServicioCuentas.instancia.comprobarVerificacion(), isTrue);
      expect(ServicioCuentas.instancia.correoPendiente, isFalse);
    },
  );

  test('iniciar sesión sin activar la cuenta sigue pendiente', () async {
    final servicio = ServicioCuentas.instancia;
    await servicio.registrar(
      nombre: 'Luis',
      correo: 'luis@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.comprador,
    );
    servicio.cerrarSesion();
    expect(servicio.correoPendiente, isFalse);

    await servicio.iniciarSesion('luis@surca.test', 'claveprueba1');
    expect(servicio.correoPendiente, isTrue);

    servicio.cerrarSesion();
    nube.verificarTodos();
    await servicio.iniciarSesion('luis@surca.test', 'claveprueba1');
    expect(servicio.correoPendiente, isFalse);
  });

  test('si falla el envío del correo igual se crea la cuenta', () async {
    final servicio = ServicioCuentas.instancia;
    // Solo falla el envío: la cuenta ya existe cuando se intenta enviar.
    final fallo = _NubeSinEnvio();
    Nube.instancia = fallo;
    await servicio.registrar(
      nombre: 'Luis',
      correo: 'luis@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.comprador,
    );
    expect(servicio.usuarioActual?.correo, 'luis@surca.test');
    expect(servicio.correoPendiente, isTrue);
  });

  testWidgets(
    'hasta activar la cuenta se ve la pantalla de revisar el correo',
    (tester) async {
      tester.view.physicalSize = const Size(360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await abrirIngreso(tester);
      await registrar(tester);

      expect(find.text('Revisa tu correo electrónico'), findsOneWidget);
      expect(find.text('prueba@surca.test'), findsOneWidget);
      expect(find.textContaining('Bienvenido,'), findsNothing);

      // Todavía sin activar: avisa y se queda.
      await tocar(tester, find.text('Ya activé mi cuenta'));
      expect(find.textContaining('Todavía no está activada'), findsOneWidget);
      expect(find.text('Revisa tu correo electrónico'), findsOneWidget);

      // Al abrir el enlace del correo, entra al catálogo.
      nube.verificarTodos();
      await tocar(tester, find.text('Ya activé mi cuenta'));
      expect(find.textContaining('Bienvenido,'), findsOneWidget);
    },
  );

  testWidgets('al activar la cuenta entra sola, sin tocar nada', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await abrirIngreso(tester);
    await registrar(tester);

    // Mientras no se activa, sigue esperando sin molestar con avisos.
    await tester.pump(const Duration(seconds: 7));
    expect(find.text('Revisa tu correo electrónico'), findsOneWidget);
    expect(find.textContaining('Todavía no está activada'), findsNothing);

    nube.verificarTodos();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bienvenido,'), findsOneWidget);
  });
}

class _NubeSinEnvio extends NubeMemoria {
  @override
  Future<void> enviarVerificacion() async {
    throw const ApiException('No pudimos conectarnos.');
  }
}
