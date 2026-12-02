import 'package:flutter/material.dart';

/// Una cabecera que sube junto con la lista de abajo. Con el teléfono acostado
/// o el teclado abierto la lista gana todo el alto.
///
/// La estructura es la misma en cualquier tamaño, así al girar o abrir el
/// teclado no se pierde lo escrito.
class CabeceraDesplazable extends StatelessWidget {
  const CabeceraDesplazable({
    super.key,
    required this.cabecera,
    required this.cuerpo,
  });

  final Widget cabecera;

  /// Su lista no debe tener un controlador propio.
  final Widget cuerpo;

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverToBoxAdapter(child: cabecera),
      ],
      body: cuerpo,
    );
  }
}
