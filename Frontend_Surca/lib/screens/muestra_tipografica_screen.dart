import 'package:flutter/material.dart';

import '../l10n/textos.dart';
import '../widgets/ancho_maximo.dart';

/// Enseña la letra del tema en cada peso declarado, para comprobar que la
/// negrita es un archivo real y no una simulada.
class MuestraTipograficaScreen extends StatelessWidget {
  const MuestraTipograficaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final tema = Theme.of(context).textTheme;
    // La familia no se escribe: sale del tema.
    final pesos = [
      (textos.pesoRegular, FontWeight.w400),
      (textos.pesoSeminegrita, FontWeight.w600),
      (textos.pesoNegrita, FontWeight.w700),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(textos.muestraTipografica)),
      body: AnchoMaximo(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            for (final (nombre, peso) in pesos) ...[
              Text(nombre, style: tema.labelMedium),
              Text(
                textos.muestraFrase,
                style: tema.headlineSmall!.copyWith(fontWeight: peso),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}
