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
