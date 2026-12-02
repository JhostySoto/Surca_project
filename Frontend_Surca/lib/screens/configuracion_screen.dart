import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/pestana_perfil.dart';
import '../widgets/selector_modo.dart';

/// Ajustes: datos personales y demostración de estados.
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
      body: AnchoMaximo(
        child: SafeArea(
          top: false,
          child: ListView(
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
            ],
          ),
        ),
      ),
    );
  }
}
