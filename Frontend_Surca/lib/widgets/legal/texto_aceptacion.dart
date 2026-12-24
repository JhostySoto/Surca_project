import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../legal/documentos.dart';
import '../../screens/documento_legal_screen.dart';

/// "Acepto los Términos y condiciones" o "Acepto la Política de privacidad",
/// con el nombre del documento como enlace. Cada uno se acepta por separado.
class TextoAceptacion extends StatefulWidget {
  const TextoAceptacion(
    this.tipo, {
    super.key,
    this.tamano = 14,
    this.discreto = false,
  });

  /// El documento que se acepta: términos o privacidad.
  final TipoLegal tipo;

  final double tamano;

  /// Enlaces sin negrita, para la tarjeta de computadora.
  final bool discreto;

  @override
  State<TextoAceptacion> createState() => _TextoAceptacionState();
}

class _TextoAceptacionState extends State<TextoAceptacion> {
  late final _enlace = TapGestureRecognizer()
    ..onTap = () => DocumentoLegalScreen.abrir(context, widget.tipo);

  @override
  void dispose() {
    _enlace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final terminos = widget.tipo == TipoLegal.terminos;
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: widget.tamano, color: colores.onSurface),
        children: [
          TextSpan(
            text: terminos
                ? textos.legalAceptoInicio
                : textos.legalAceptoPrivacidad,
          ),
          TextSpan(
            text: terminos ? textos.legalTerminos : textos.legalPrivacidad,
            style: TextStyle(
              color: colores.primary,
              fontWeight: widget.discreto ? FontWeight.w400 : FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
            recognizer: _enlace,
          ),
        ],
      ),
    );
  }
}
