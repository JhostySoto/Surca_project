import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/theme/app_theme.dart';
import 'package:surca/theme/control_tema.dart';

import 'ayudas.dart';

void main() {
  tearDown(() {
    ControlTema.instancia.value = ThemeMode.system;
    SurcaColors.oscuro = false;
  });

  testWidgets('sin elegir, la app sigue el modo del teléfono', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await abrirIngreso(tester);
    final contexto = tester.element(find.byType(Scaffold).last);
    expect(Theme.of(contexto).brightness, Brightness.dark);
  });

  testWidgets('el interruptor del perfil cambia toda la app sin sacar de la '
      'pantalla', (tester) async {
    await abrirIngreso(tester);
    await registrar(tester);
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    final interruptor = find.byType(SwitchListTile);
    await tester.ensureVisible(interruptor);
    await tester.pumpAndSettle();
    Color? colorTitulo() =>
        tester.widget<Text>(find.text('Modo oscuro')).style?.color;
    final antes = colorTitulo();

    await tester.tap(interruptor);
    await tester.pumpAndSettle();

    expect(ControlTema.instancia.value, ThemeMode.dark);
    expect(colorTitulo(), isNot(antes));
    expect(find.text('Modo oscuro'), findsOneWidget);
    final contexto = tester.element(interruptor);
    expect(Theme.of(contexto).brightness, Brightness.dark);
  });
}
