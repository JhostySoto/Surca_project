import 'package:flutter/material.dart';

import '../data/servicio_cuentas.dart';
import '../screens/welcome_screen.dart';
import '../l10n/traductor.dart';

/// Cierra la sesión y vuelve a la bienvenida.
class BotonSalir extends StatelessWidget {
  const BotonSalir({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Cerrar sesión'.tr,
      icon: const Icon(Icons.logout_rounded),
      onPressed: () => salirDeLaCuenta(context),
    );
  }
}

/// Cierra la sesión y vuelve a la bienvenida.
void salirDeLaCuenta(BuildContext context) {
  ServicioCuentas.instancia.cerrarSesion();
  Navigator.of(context)
      .pushNamedAndRemoveUntil(WelcomeScreen.ruta, (_) => false);
}
