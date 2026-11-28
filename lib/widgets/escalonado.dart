import 'package:flutter/material.dart';

/// Hace entrar un elemento un poco después que el anterior, apareciendo desde
/// un lado.
class Escalonado extends StatelessWidget {
  const Escalonado({
    super.key,
    required this.presencia,
    required this.orden,
    required this.lado,
    required this.child,
  });

  /// 0 es oculto y 1 es en su lugar.
  final Animation<double> presencia;

  /// Posición del elemento en la lista, desde 0.
  final int orden;

  /// -1 entra desde la izquierda y 1 desde la derecha.
  final double lado;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inicio = orden * 0.05; // alcanza para siete elementos
    final avance = presencia.drive(
      CurveTween(
        curve: Interval(inicio, inicio + 0.65, curve: Curves.easeOutCubic),
      ),
    );
    // Se mueve la imagen ya dibujada, sin reconstruir el campo en cada cuadro.
    return FadeTransition(
      opacity: avance,
      child: SlideTransition(
        position: avance.drive(
          Tween(begin: Offset(lado * 0.12, 0), end: Offset.zero),
        ),
        child: RepaintBoundary(child: child),
      ),
    );
  }
}
