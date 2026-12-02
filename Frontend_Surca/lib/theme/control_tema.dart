import 'package:flutter/material.dart';

/// Modo claro u oscuro elegido. La app siempre abre en claro, aunque el
/// teléfono esté en oscuro, y solo cambia si la persona usa el interruptor del
/// perfil. Se recuerda mientras la app está abierta.
class ControlTema extends ValueNotifier<ThemeMode> {
  ControlTema._() : super(ThemeMode.light);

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
