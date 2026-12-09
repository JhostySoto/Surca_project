import 'package:flutter/material.dart';

import '../widgets/formulario_cuenta.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/pestana_perfil.dart';

/// Ajustes: datos personales.
class ConfiguracionScreen extends StatelessWidget {
  const ConfiguracionScreen({super.key});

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
            ],
          ),
        ),
      ),
    );
  }
}
