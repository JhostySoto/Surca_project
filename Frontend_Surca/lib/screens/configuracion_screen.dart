import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/formulario_cuenta.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/pestana_perfil.dart';
import '../l10n/textos.dart';
import '../l10n/traductor.dart';
import 'muestra_tipografica_screen.dart';

/// Ajustes: datos personales.
class ConfiguracionScreen extends StatelessWidget {
  const ConfiguracionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.textos.configuracion)),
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
              // Solo al desarrollar.
              if (kDebugMode)
                OpcionMenu(
                  icono: Icons.text_fields_rounded,
                  texto: context.textos.muestraTipografica,
                  alPulsar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MuestraTipograficaScreen(),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
