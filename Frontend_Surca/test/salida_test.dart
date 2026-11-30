import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/editar_perfil_screen.dart';
import 'package:surca/screens/publicar_producto_screen.dart';

const _usuario = Usuario(
  nombre: 'Persona de Prueba',
  correo: 'prueba@surca.test',
  rol: Rol.comprador,
);

/// Abre el formulario desde una pantalla anterior, para poder volver.
Future<void> _abrir(WidgetTester tester, Widget formulario) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => formulario)),
          child: const Text('Abrir'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

Future<void> _gestoAtras(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _flecha(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

final _aviso = find.text('¿Salir sin guardar?');

void main() {
  final formularios = <String, (Widget, Key)>{
    'publicar producto': (
      const PublicarProductoScreen(),
      const Key('campo_producto'),
    ),
    'editar perfil': (
      const EditarPerfilScreen(usuario: _usuario),
      const Key('perfil_nombre'),
    ),
  };

  for (final MapEntry(key: nombre, value: (pantalla, campo))
      in formularios.entries) {
    testWidgets('$nombre: sin cambios sale sin preguntar', (tester) async {
      await _abrir(tester, pantalla);
      await _gestoAtras(tester);
      expect(_aviso, findsNothing);
      expect(find.text('Abrir'), findsOneWidget);
    });

    for (final (modo, volver) in [
      ('la flecha', _flecha),
      ('el gesto', _gestoAtras),
    ]) {
      testWidgets('$nombre: con cambios, $modo pregunta antes', (tester) async {
        await _abrir(tester, pantalla);
        await tester.enterText(find.byKey(campo), 'Texto nuevo');
        await tester.pump();

        await volver(tester);
        expect(_aviso, findsOneWidget);
        await tester.tap(find.text('Seguir editando'));
        await tester.pumpAndSettle();
        expect(find.text('Texto nuevo'), findsOneWidget);

        await volver(tester);
        await tester.tap(find.text('Salir'));
        await tester.pumpAndSettle();
        expect(find.text('Abrir'), findsOneWidget);
        expect(find.byKey(campo), findsNothing);
      });
    }
  }
}
