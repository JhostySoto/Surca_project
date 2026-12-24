import 'package:flutter/foundation.dart';

import 'entrega_ejemplo.dart';

/// Quién está disponible para recibir pedidos. Lo cambia el repartidor y lo
/// cuenta el administrador. Sin la API dura mientras la app esté abierta.
class AlmacenDisponibilidad {
  AlmacenDisponibilidad._();

  static final cambios = ValueNotifier<Map<String, bool>>({});

  /// Quien nunca lo ha tocado está disponible.
  static bool de(String cuenta) => cambios.value[cuenta] ?? true;

  static void guardar(String cuenta, bool disponible) =>
      cambios.value = {...cambios.value, cuenta: disponible};

  static void reiniciar() => cambios.value = {};

  /// DATOS SIMULADOS: los repartidores de ejemplo más los que hayan usado la
  /// app, para el panel del administrador sin la API.
  static ({int total, int activos}) simulados() {
    final cuentas = {
      repartidorEjemplo.nombre,
      'Repartidor de Prueba',
      ...cambios.value.keys,
    };
    return (total: cuentas.length, activos: cuentas.where(de).length);
  }
}
