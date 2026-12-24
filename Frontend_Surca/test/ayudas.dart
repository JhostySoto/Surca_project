import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/main.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/widgets/pestana_perfil.dart';

/// Espera a que termine la entrada. El fondo sigue en movimiento, así que
/// aquí no sirve pumpAndSettle.
Future<void> pasarEntrada(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 5));
}

/// Abre la app y pasa de la bienvenida al inicio de sesión.
Future<void> abrirIngreso(WidgetTester tester) async {
  await tester.pumpWidget(const SurcaApp());
  await pasarEntrada(tester);
  await tester.tap(find.text('Iniciar sesión').first);
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, Finder donde) async {
  await tester.ensureVisible(donde);
  await tester.pumpAndSettle();
  await tester.tap(donde);
  await tester.pumpAndSettle();
}

/// Desde el inicio de sesión, crea una cuenta con datos de prueba.
Future<void> registrar(
  WidgetTester tester, {
  String contrasena = 'claveprueba1',
  bool aceptar = true,
  Rol rol = Rol.comprador,
}) async {
  await _tocar(tester, find.text('Crear cuenta'));
  await _tocar(tester, find.text(rol.etiqueta));
  await tester.enterText(
    find.byKey(const Key('campo_nombre')),
    'Persona de Prueba',
  );
  await tester.enterText(
    find.byKey(const Key('campo_correo')),
    'prueba@surca.test',
  );
  await tester.enterText(find.byKey(const Key('campo_contrasena')), contrasena);
  if (aceptar) {
    // Se toca la casilla: en medio del renglón está el enlace al documento.
    for (final clave in ['acepta_terminos', 'acepta_privacidad']) {
      await _tocar(
        tester,
        find.descendant(
          of: find.byKey(Key(clave)),
          matching: find.byType(Checkbox),
          matchRoot: true,
        ),
      );
    }
  }
  await _tocar(tester, find.text('Registrarme'));
}

/// Desde el inicio del comprador, sale de la cuenta en la sección Perfil.
Future<void> cerrarSesion(WidgetTester tester) async {
  await _tocar(tester, find.text('Perfil'));
  final salir = find.text('Cerrar sesión');
  // El botón queda al final de la lista, hay que bajar hasta él.
  await tester.scrollUntilVisible(
    salir,
    200,
    scrollable: find.descendant(
      of: find.byType(PestanaPerfil),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.ensureVisible(salir);
  await tester.pumpAndSettle();
  await tester.tap(salir);
  await pasarEntrada(tester); // se vuelve a la bienvenida
}

/// Llena el inicio de sesión.
Future<void> ingresar(
  WidgetTester tester, {
  String contrasena = 'claveprueba1',
}) async {
  await tester.enterText(
    find.byKey(const Key('campo_correo')),
    'prueba@surca.test',
  );
  await tester.enterText(find.byKey(const Key('campo_contrasena')), contrasena);
  await _tocar(tester, find.text('Entrar'));
}

/// Un productor nuevo llena los datos de su local antes de ver Mi catálogo.
Future<void> llenarDatosProductor(
  WidgetTester tester, {
  String local = 'Finca Prueba',
  String origen = 'Sector San Lucas',
}) async {
  expect(find.text('Cuéntanos de tu local'), findsOneWidget);
  await tester.enterText(find.byKey(const Key('local_nombre')), local);
  await tester.enterText(find.byKey(const Key('local_origen')), origen);
  await _tocar(tester, find.text('Guardar y seguir'));
}

/// Toca la flecha de volver. `tester.pageBack` la busca por su nombre en inglés.
Future<void> volver(WidgetTester tester) => tester.tap(find.byType(BackButton));
