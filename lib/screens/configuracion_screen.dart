import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../theme/app_theme.dart';
import '../widgets/boton_salir.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/pestana_perfil.dart';
import '../widgets/selector_modo.dart';

/// Ajustes de la cuenta: datos personales, demostración de estados y salida.
class ConfiguracionScreen extends StatelessWidget {
  const ConfiguracionScreen({
    super.key,
    required this.modo,
    required this.alElegirModo,
  });

  /// Para mostrar en la demostración cada estado del catálogo.
  final ModoSimulado modo;
  final ValueChanged<ModoSimulado> alElegirModo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          OpcionMenu(
            icono: Icons.shield_outlined,
            texto: 'Tus datos personales',
            alPulsar: () => verAvisoDatos(context),
          ),
          ListTile(
            title: const Text('Probar estados del catálogo'),
            subtitle: Text(modo.etiqueta),
            trailing: SelectorModo(actual: modo, alElegir: alElegirModo),
          ),
          const Divider(color: SurcaColors.borde),
          const SizedBox(height: 8),
          Tooltip(
            message: 'Cerrar sesión',
            child: TextButton.icon(
              onPressed: () => salirDeLaCuenta(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Salir de mi cuenta',
                style: TextStyle(fontSize: 17),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
