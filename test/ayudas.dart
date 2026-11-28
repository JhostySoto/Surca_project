import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/main.dart';
import 'package:surca/models/usuario.dart';

/// Abre la app y pasa de la bienvenida al inicio de sesión.
Future<void> abrirIngreso(WidgetTester tester) async {
  await tester.pumpWidget(const SurcaApp());
  await tester.pumpAndSettle(); // termina la animación de entrada
  await tester.tap(find.text('Iniciar'));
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
  await tester.enterText(find.byKey(const Key('campo_nombre')), 'Persona de Prueba');
  await tester.enterText(find.byKey(const Key('campo_correo')), 'prueba@surca.test');
  await tester.enterText(find.byKey(const Key('campo_contrasena')), contrasena);
  if (aceptar) await _tocar(tester, find.byType(CheckboxListTile));
  await _tocar(tester, find.text('Registrarme'));
}

/// Desde el inicio del comprador, sale de la cuenta en la sección Perfil.
Future<void> cerrarSesion(WidgetTester tester) async {
  await _tocar(tester, find.text('Perfil'));
  await _tocar(tester, find.text('Configuración'));
  await _tocar(tester, find.byTooltip('Cerrar sesión'));
}

/// Llena el inicio de sesión.
Future<void> ingresar(WidgetTester tester, {String contrasena = 'claveprueba1'}) async {
  await tester.enterText(find.byKey(const Key('campo_correo')), 'prueba@surca.test');
  await tester.enterText(find.byKey(const Key('campo_contrasena')), contrasena);
  await _tocar(tester, find.text('Entrar'));
}
