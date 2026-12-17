import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../legal/control_cookies.dart';
import '../../legal/documentos.dart';
import '../../screens/documento_legal_screen.dart';

/// Fila de enlaces al pie: términos, privacidad y, en la web, las cookies.
class EnlacesLegales extends StatelessWidget {
  const EnlacesLegales({super.key, this.color});

  /// Color del texto; sin él, el de la letra secundaria del tema.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final estilo = TextStyle(
      fontSize: 12.5,
      color: color ?? Theme.of(context).colorScheme.secondary,
      decoration: TextDecoration.underline,
    );
    Widget enlace(String texto, VoidCallback alTocar) => InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Text(texto, style: estilo),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        enlace(
          textos.legalTerminos,
          () => DocumentoLegalScreen.abrir(context, TipoLegal.terminos),
        ),
        enlace(
          textos.legalPrivacidad,
          () => DocumentoLegalScreen.abrir(context, TipoLegal.privacidad),
        ),
        enlace(
          textos.legalCookies,
          () => DocumentoLegalScreen.abrir(context, TipoLegal.cookies),
        ),
        if (ControlCookies.usaCookies)
          enlace(
            textos.cookiesPreferenciasMenu,
            ControlCookies.instancia.reabrir,
          ),
      ],
    );
  }
}
