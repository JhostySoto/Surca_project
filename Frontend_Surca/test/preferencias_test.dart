import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:surca/data/preferencias.dart';
import 'package:surca/l10n/traductor.dart';
import 'package:surca/legal/control_cookies.dart';
import 'package:surca/theme/control_tema.dart';

void main() {
  setUp(() {
    ControlCookies.soloWeb = false;
    Preferencias.reiniciar();
    ControlTema.instancia.value = ThemeMode.light;
    ControlIdioma.instancia.value = const Locale('es');
  });

  test('el modo oscuro y el idioma se guardan al cambiarlos', () async {
    SharedPreferences.setMockInitialValues({});
    await Preferencias.iniciar();

    ControlTema.instancia.value = ThemeMode.dark;
    ControlIdioma.instancia.elegir(const Locale('en'));

    final guardadas = await SharedPreferences.getInstance();
    expect(guardadas.getString(Preferencias.claveModo), 'dark');
    expect(guardadas.getString(Preferencias.claveIdioma), 'en');
  });

  test('al abrir la app otra vez se recupera lo guardado', () async {
    SharedPreferences.setMockInitialValues({
      Preferencias.claveModo: 'dark',
      Preferencias.claveIdioma: 'en',
    });
    await Preferencias.iniciar();

    expect(ControlTema.instancia.value, ThemeMode.dark);
    expect(ControlIdioma.instancia.value, const Locale('en'));
  });

  test('si no hay nada guardado queda en claro y en español', () async {
    SharedPreferences.setMockInitialValues({});
    await Preferencias.iniciar();

    expect(ControlTema.instancia.value, ThemeMode.light);
    expect(ControlIdioma.instancia.value, const Locale('es'));
  });

  test('un valor raro guardado se ignora', () async {
    SharedPreferences.setMockInitialValues({
      Preferencias.claveModo: 'morado',
      Preferencias.claveIdioma: 'fr',
    });
    await Preferencias.iniciar();

    expect(ControlTema.instancia.value, ThemeMode.light);
    expect(ControlIdioma.instancia.value, const Locale('es'));
  });

  test('en la web no se usa: ahí manda la elección de cookies', () async {
    ControlCookies.soloWeb = true;
    SharedPreferences.setMockInitialValues({Preferencias.claveModo: 'dark'});
    await Preferencias.iniciar();

    expect(ControlTema.instancia.value, ThemeMode.light);
  });
}
