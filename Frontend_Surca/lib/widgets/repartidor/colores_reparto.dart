import 'package:flutter/material.dart';

/// Colores que distinguen las secciones del repartidor: amarillo para lo que
/// hay que tener presente (en ruta, notas, cobro) y rojo para problemas y para
/// el destino pendiente. Cada uno trae fondo y letra, en claro y en oscuro.
typedef Tono = ({Color fondo, Color letra});

Tono tonoAmarillo(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
    ? (fondo: const Color(0xFFFFE9A8), letra: const Color(0xFF6B4A00))
    : (fondo: const Color(0xFF47390C), letra: const Color(0xFFFFDA6B));

Tono tonoRojo(BuildContext context) =>
    Theme.of(context).brightness == Brightness.light
    ? (fondo: const Color(0xFFFBE0DC), letra: const Color(0xFFB3261E))
    : (fondo: const Color(0xFF4C1F1B), letra: const Color(0xFFFFB4AB));

/// Interruptor de disponibilidad: rojo cuando está apagado.
class InterruptorDisponible extends StatelessWidget {
  const InterruptorDisponible({
    super.key,
    required this.valor,
    required this.alCambiar,
  });

  final bool valor;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) {
    final rojo = tonoRojo(context);
    return Switch(
      value: valor,
      onChanged: alCambiar,
      inactiveTrackColor: rojo.letra,
      inactiveThumbColor: rojo.fondo,
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (estados) => estados.contains(WidgetState.selected) ? null : rojo.letra,
      ),
    );
  }
}
