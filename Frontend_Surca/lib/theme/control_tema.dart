import 'package:flutter/material.dart';

/// Modo claro u oscuro elegido. Mientras no se elija, sigue al teléfono.
/// Se recuerda mientras la app está abierta.
class ControlTema extends ValueNotifier<ThemeMode> {
  ControlTema._() : super(ThemeMode.system);

  static final instancia = ControlTema._();

  /// Indica si con la elección actual toca mostrar el tema oscuro.
  bool get esOscuro => switch (value) {
    ThemeMode.light => false,
    ThemeMode.dark => true,
    ThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark,
  };
}
