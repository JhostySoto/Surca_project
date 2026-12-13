import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/welcome_screen.dart';

import 'ayudas.dart';

void main() {
  final cuentas = ServicioCuentas.instancia;
  setUp(cuentas.limpiar);
  tearDown(cuentas.limpiar);

  test('tras 5 contraseñas malas hay que esperar 5 minutos', () async {
    final servicio = ServicioCuentas(demora: Duration.zero);
    var reloj = DateTime(2026, 1, 1, 12);
    servicio.ahora = () => reloj;
    Future<String> intentar(String correo, String clave) => servicio
        .iniciarSesion(correo, clave)
        .then((_) => 'dentro', onError: (e) => (e as ApiException).mensaje);
    await servicio.registrar(
      nombre: 'Persona de Prueba',
      correo: 'prueba@surca.test',
      contrasena: 'claveprueba1',
      rol: Rol.comprador,
    );

    for (var i = 0; i < ServicioCuentas.maxIntentos; i++) {
      expect(
        await intentar('prueba@surca.test', 'mala'),
        'Correo o contraseña incorrectos.',
      );
    }
    // Ni la contraseña correcta entra mientras dura la espera.
    expect(
      await intentar('PRUEBA@surca.test ', 'claveprueba1'),
      startsWith('Demasiados intentos'),
    );
    reloj = reloj.add(ServicioCuentas.esperaTrasFallos);
    expect(await intentar('prueba@surca.test', 'claveprueba1'), 'dentro');
  });

  testWidgets('fuera más de una hora se pide ingresar otra vez', (
    tester,
  ) async {
    var reloj = DateTime(2026, 1, 1, 12);
    cuentas.ahora = () => reloj;
    await abrirIngreso(tester);
    await registrar(tester);
    expect(cuentas.usuarioActual, isNotNull);

    Future<void> salirYVolver(Duration fuera) async {
      for (final estado in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(estado);
      }
      reloj = reloj.add(fuera);
      for (final estado in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(estado);
      }
      await tester.pumpAndSettle();
    }

    await salirYVolver(const Duration(minutes: 59));
    expect(cuentas.usuarioActual, isNotNull);

    await salirYVolver(const Duration(minutes: 61));
    expect(cuentas.usuarioActual, isNull);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.textContaining('Tu sesión venció'), findsOneWidget);
    expect(find.byType(SurcaApp), findsOneWidget);
  });
}
