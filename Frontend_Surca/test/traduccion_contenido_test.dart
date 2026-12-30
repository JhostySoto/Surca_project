import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/l10n/traductor.dart';

// Textos inventados, como los que mandaría el servidor.
void main() {
  tearDown(() {
    contenidoTraducido.clear();
    ControlIdioma.instancia.elegir(const Locale('es'));
  });

  test('lo que escribe el productor se ve en inglés solo en ese idioma', () {
    contenidoTraducido['Tomate de la huerta'] = 'Tomato from the garden';
    ControlIdioma.instancia.elegir(const Locale('es'));
    expect('Tomate de la huerta'.tr, 'Tomate de la huerta');
    ControlIdioma.instancia.elegir(const Locale('en'));
    expect('Tomate de la huerta'.tr, 'Tomato from the garden');
    // Sin traducción todavía, se ve como lo escribió.
    expect('Melloco fresco'.tr, 'Melloco fresco');
  });
}
