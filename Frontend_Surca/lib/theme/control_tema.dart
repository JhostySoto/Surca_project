import 'package:flutter/material.dart';

/// Modo claro u oscuro elegido. La app abre en claro la primera vez, aunque el
/// teléfono esté en oscuro, y solo cambia si la persona usa el interruptor del
/// perfil. Lo elegido se guarda con shared_preferences (ver `Preferencias`) y
/// se recupera al abrir la app otra vez.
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
