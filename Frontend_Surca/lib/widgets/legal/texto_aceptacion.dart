import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../legal/documentos.dart';
import '../../screens/documento_legal_screen.dart';

/// "Acepto los Términos y condiciones y la Política de privacidad", con los dos
/// nombres como enlaces a los documentos.
class TextoAceptacion extends StatefulWidget {
  const TextoAceptacion({super.key, this.tamano = 14});

  final double tamano;

  @override
  State<TextoAceptacion> createState() => _TextoAceptacionState();
}

class _TextoAceptacionState extends State<TextoAceptacion> {
  late final _terminos = TapGestureRecognizer()
    ..onTap = () => DocumentoLegalScreen.abrir(context, TipoLegal.terminos);
  late final _privacidad = TapGestureRecognizer()
    ..onTap = () => DocumentoLegalScreen.abrir(context, TipoLegal.privacidad);

  @override
  void dispose() {
    _terminos.dispose();
    _privacidad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final enlace = TextStyle(
      color: colores.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: widget.tamano, color: colores.onSurface),
        children: [
          TextSpan(text: textos.legalAceptoInicio),
          TextSpan(
            text: textos.legalTerminos,
            style: enlace,
            recognizer: _terminos,
          ),
          TextSpan(text: textos.legalAceptoMedio),
          TextSpan(
            text: textos.legalPrivacidad,
            style: enlace,
            recognizer: _privacidad,
          ),
        ],
      ),
    );
  }
}
