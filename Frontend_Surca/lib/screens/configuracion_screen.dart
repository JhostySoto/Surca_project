import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../legal/control_cookies.dart';
import '../legal/documentos.dart';
import 'documento_legal_screen.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/pestana_perfil.dart';
import '../l10n/textos.dart';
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
                texto: context.textos.legalPrivacidad,
                alPulsar: () =>
                    DocumentoLegalScreen.abrir(context, TipoLegal.privacidad),
              ),
              OpcionMenu(
                icono: Icons.description_outlined,
                texto: context.textos.legalTerminos,
                alPulsar: () =>
                    DocumentoLegalScreen.abrir(context, TipoLegal.terminos),
              ),
              OpcionMenu(
                icono: Icons.cookie_outlined,
                texto: context.textos.legalCookies,
                alPulsar: () =>
                    DocumentoLegalScreen.abrir(context, TipoLegal.cookies),
              ),
              // Solo la web usa cookies.
              if (ControlCookies.usaCookies)
                OpcionMenu(
                  icono: Icons.tune_rounded,
                  texto: context.textos.cookiesPreferenciasMenu,
                  alPulsar: ControlCookies.instancia.reabrir,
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
