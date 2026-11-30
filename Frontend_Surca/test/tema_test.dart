import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/main.dart';
import 'package:surca/theme/app_theme.dart';
import 'package:surca/theme/control_tema.dart';

import 'ayudas.dart';

void main() {
  setUp(ServicioCuentas.instancia.limpiar);
  tearDown(() {
    ControlTema.instancia.value = ThemeMode.system;
    SurcaColors.oscuro = false;
  });

  testWidgets('con el teléfono en oscuro, la bienvenida y el ingreso siguen '
      'claros y la cuenta se ve oscura', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    Brightness brillo(Finder donde) =>
        Theme.of(tester.element(donde)).brightness;

    await tester.pumpWidget(const SurcaApp());
    await pasarEntrada(tester);
    expect(brillo(find.text('Iniciar')), Brightness.light);

    await tester.tap(find.text('Iniciar'));
    await tester.pumpAndSettle();
    expect(brillo(find.text('Entrar')), Brightness.light);

    await registrar(tester);
    expect(brillo(find.text('Catálogo').first), Brightness.dark);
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
