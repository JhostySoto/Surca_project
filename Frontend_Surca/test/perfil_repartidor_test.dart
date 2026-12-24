import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/screens/repartidor_screen.dart';
import 'package:surca/widgets/repartidor/perfil_repartidor.dart';

/// Imagen de un píxel (simulada).
final _foto = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  tearDown(AlmacenRepartidor.reiniciar);

  for (final (nombre, medida) in [
    ('computadora', Size(1400, 900)),
    ('teléfono', Size(400, 860)),
  ]) {
    testWidgets('el repartidor edita su perfil y sube foto en $nombre', (
      tester,
    ) async {
      tester.view.physicalSize = medida;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      AlmacenRepartidor.elegirFoto = (_) async => _foto;
      await tester.pumpWidget(const MaterialApp(home: RepartidorScreen()));

      await tester.tap(
        medida.width > 1000 ? find.byTooltip('Perfil') : find.text('Perfil'),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        medida.width > 1000
            ? find.text('Editar perfil')
            : find.byTooltip('Editar perfil'),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Subir foto'));
      await tester.pumpAndSettle();
      expect(find.text('Cambiar foto'), findsOneWidget);

      // Un celular mal escrito no deja guardar.
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Empieza con 09 y tiene 10 números'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Ana Prueba');
      await tester.enterText(find.byType(TextFormField).at(1), '0999999999');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      final datos = AlmacenRepartidor.de('Carlos M.');
      expect(datos.nombre, 'Ana Prueba');
      expect(datos.foto, isNotNull);
      expect(find.text('Ana Prueba'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
