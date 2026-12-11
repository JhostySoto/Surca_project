import 'package:flutter/material.dart';

/// En ventanas anchas (tableta o ventana grande) el contenido se queda en una
/// columna centrada, para que los textos y botones no se estiren de lado a
/// lado. Se mide el ancho disponible, no el tipo de equipo.
class AnchoMaximo extends StatelessWidget {
  const AnchoMaximo({super.key, this.ancho = 640, required this.child});

  /// Por encima de este ancho sobra espacio a los lados.
  final double ancho;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: ancho),
        child: child,
      ),
    );
  }
}

/// Centra el contenido en una columna cuando la ventana es grande (computadora
/// o tableta). En el teléfono, de pie o acostado, no cambia nada.
class Centrado extends StatelessWidget {
  const Centrado({super.key, this.ancho = 720, required this.child});

  final double ancho;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Con menos de 600 de alto es un teléfono acostado.
    final alta = MediaQuery.sizeOf(context).height >= 600;
    return LayoutBuilder(
      builder: (context, limites) => !alta || limites.maxWidth <= ancho
          ? child
          : Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: ancho, child: child),
            ),
    );
  }
}
