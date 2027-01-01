import 'package:flutter/material.dart';

import 'colores_registro.dart';

/// Tarjeta que se elige tocándola: un vehículo o un turno.
class TarjetaOpcion extends StatelessWidget {
  const TarjetaOpcion({
    super.key,
    required this.elegida,
    required this.alTocar,
    required this.child,
  });

  final bool elegida;
  final VoidCallback alTocar;
  final Widget child;

  static const _fondoElegida = Color(0xFFE8F0E2);

  @override
  Widget build(BuildContext context) {
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: elegida ? ColoresRegistro.verde : ColoresRegistro.borde,
        width: elegida ? 2 : 1.2,
      ),
    );
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida ? _fondoElegida : ColoresRegistro.campo,
        shape: forma,
        child: InkWell(
          onTap: alTocar,
          customBorder: forma,
          child: Padding(padding: const EdgeInsets.all(8), child: child),
        ),
      ),
    );
  }
}
