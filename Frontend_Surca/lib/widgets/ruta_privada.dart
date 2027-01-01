import 'package:flutter/material.dart';

import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import '../screens/welcome_screen.dart';

/// Guarda de las rutas privadas: sin sesión activada, o con el tipo de cuenta
/// equivocado, se muestra la bienvenida en lugar de la pantalla pedida.
class RutaPrivada extends StatefulWidget {
  const RutaPrivada({super.key, required this.child, this.rol});

  final Widget child;

  /// Si se indica, solo entra ese tipo de cuenta.
  final Rol? rol;

  @override
  State<RutaPrivada> createState() => _RutaPrivadaState();
}

class _RutaPrivadaState extends State<RutaPrivada> {
  // Se decide al abrir la ruta: al cerrar sesión la navegación ya la quita.
  late final bool _permitida = _revisar();

  bool _revisar() {
    final servicio = ServicioCuentas.instancia;
    final usuario = servicio.usuarioActual;
    if (usuario == null || servicio.correoPendiente) return false;
    return widget.rol == null ||
        usuario.rol == widget.rol ||
        (widget.rol == Rol.admin && usuario.rol == Rol.superadmin);
  }

  @override
  Widget build(BuildContext context) =>
      _permitida ? widget.child : const WelcomeScreen();
}
