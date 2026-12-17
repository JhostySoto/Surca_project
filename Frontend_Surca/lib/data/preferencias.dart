import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/traductor.dart';
import '../legal/control_cookies.dart';
import '../theme/control_tema.dart';

/// Configuraciones pequeñas que deben sobrevivir al cierre de la app: el modo
/// claro u oscuro y el idioma. Van en shared_preferences porque son datos
/// chicos y sin riesgo. Las contraseñas y los tokens NO van aquí.
///
/// En la web no se usa: ahí lo guarda [ControlCookies], y solo si la persona
/// aceptó las cookies de preferencias.
class Preferencias {
  Preferencias._();

  static const claveModo = 'modo_tema';
  static const claveIdioma = 'idioma';

  static SharedPreferences? _guardadas;

  /// Lee lo guardado y desde entonces guarda cada cambio. Se llama una vez, al
  /// abrir la app y antes de mostrar la primera pantalla.
  static Future<void> iniciar() async {
    if (ControlCookies.usaCookies) return;
    try {
      _guardadas = await SharedPreferences.getInstance();
    } catch (_) {
      // Si el teléfono no deja guardar, la app sigue con los valores de siempre.
      return;
    }
    _restaurar();
    ControlTema.instancia.addListener(_guardarModo);
    ControlIdioma.instancia.addListener(_guardarIdioma);
  }

  static void _restaurar() {
    final modo = _guardadas?.getString(claveModo);
    for (final opcion in ThemeMode.values) {
      if (opcion.name == modo) ControlTema.instancia.value = opcion;
    }
    final idioma = _guardadas?.getString(claveIdioma);
    if (idioma == 'es' || idioma == 'en') {
      ControlIdioma.instancia.elegir(Locale(idioma!));
    }
  }

  static void _guardarModo() {
    _guardadas?.setString(claveModo, ControlTema.instancia.value.name);
  }

  static void _guardarIdioma() {
    _guardadas?.setString(
      claveIdioma,
      ControlIdioma.instancia.value.languageCode,
    );
  }

  /// Deja de escuchar y olvida lo guardado. Lo usan las pruebas.
  static void reiniciar() {
    ControlTema.instancia.removeListener(_guardarModo);
    ControlIdioma.instancia.removeListener(_guardarIdioma);
    _guardadas = null;
  }
}
