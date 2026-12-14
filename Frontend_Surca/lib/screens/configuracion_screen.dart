import 'package:flutter/material.dart';

import '../widgets/formulario_cuenta.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/pestana_perfil.dart';
import '../l10n/traductor.dart';

/// Ajustes: datos personales.
class ConfiguracionScreen extends StatelessWidget {
  const ConfiguracionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Configuración'.tr)),
      body: AnchoMaximo(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              OpcionMenu(
                icono: Icons.shield_outlined,
                texto: 'Tus datos personales'.tr,
                alPulsar: () => verAvisoDatos(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
