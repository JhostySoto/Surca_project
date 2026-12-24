import 'package:flutter/widgets.dart';

import 'control_cookies.dart';

/// Avisa a [ControlCookies] si la pantalla de encima es la de mirar sin cuenta.
class ObservadorVistaPublica extends NavigatorObserver {
  ObservadorVistaPublica(this.ruta);

  /// El nombre de la ruta pública.
  final String ruta;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    final publica = topRoute.settings.name == ruta;
    // El Navigator puede avisar mientras se dibuja: se espera al final.
    WidgetsBinding.instance
      ..addPostFrameCallback(
        (_) => ControlCookies.instancia.enVistaPublica(publica),
      )
      ..ensureVisualUpdate();
  }
}
