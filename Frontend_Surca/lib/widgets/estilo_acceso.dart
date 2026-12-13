import 'package:flutter/material.dart';

/// Avisa a los campos y botones del ingreso que van dentro de la tarjeta de
/// computadora: etiqueta arriba, medidas compactas y bordes suaves.
class EstiloAcceso extends InheritedWidget {
  const EstiloAcceso({super.key, required super.child});

  static const verde = Color(0xFF224B2C);
  static const marron = Color(0xFF7D5333);
  static const crema = Color(0xFFF2EDE0);
  static const borde = Color(0xFFE5DEC9);
  static const texto = Color(0xFF2E3128);
  static const textoSuave = Color(0xFF5C5549);

  static bool enTarjeta(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EstiloAcceso>() != null;

  @override
  bool updateShouldNotify(EstiloAcceso anterior) => false;
}
