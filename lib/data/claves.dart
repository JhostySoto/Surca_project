import 'dart:math';

/// Clave que identifica un envío, para que el servidor no lo guarde dos veces.
String nuevaClave() =>
    // El límite es un número fijo: en la web "1 << 32" vale cero y falla.
    '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(0x7fffffff)}';
