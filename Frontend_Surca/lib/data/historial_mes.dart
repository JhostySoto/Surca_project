/// Consulta del historial por mes. El reparto todavía no está en la API ni en
/// la base, así que la respuesta es simulada.
library;

import 'entrega_ejemplo.dart';

/// Cuántas consultas se permiten seguidas. Al pasarse hay que esperar. Cuando
/// exista la ruta en la API, el servidor también debe poner este límite.
class LimiteConsultas {
  LimiteConsultas({
    this.maximo = 2,
    this.ventana = const Duration(minutes: 1),
    DateTime Function()? ahora,
  }) : ahora = ahora ?? DateTime.now;

  final int maximo;
  final Duration ventana;
  DateTime Function() ahora;
  final _hechas = <DateTime>[];

  /// El que usa el historial. Vive mientras la app esté abierta, así que
  /// cambiar de pestaña no lo reinicia.
  static final historial = LimiteConsultas();

  /// Cuenta una consulta. Devuelve null si se puede hacer, o cuánto falta.
  Duration? intentar() {
    final momento = ahora();
    _hechas.removeWhere((t) => momento.difference(t) >= ventana);
    if (_hechas.length >= maximo) {
      return ventana - momento.difference(_hechas.first);
    }
    _hechas.add(momento);
    return null;
  }

  void reiniciar() => _hechas.clear();
}

/// Lo que hizo el repartidor en un mes.
class ResumenMes {
  const ResumenMes(this.mes, this.semanas);

  /// Primer día del mes consultado.
  final DateTime mes;

  /// Entregas de cada semana.
  final List<int> semanas;

  int get entregas => semanas.fold(0, (suma, n) => suma + n);
  int get ganadoCentavos => entregas * costoEnvioSimuladoCentavos;

  /// Unos 4,2 km por entrega.
  double get km => entregas * 4.2;
}

/// GET /repartidores/yo/historial?mes= (todavía simulado).
Future<ResumenMes> consultarMes(DateTime mes) async {
  await Future<void>.delayed(const Duration(milliseconds: 400));
  return ResumenMes(mes, [
    for (var semana = 0; semana < 4; semana++)
      3 + (mes.month * 5 + semana * 3) % 8,
  ]);
}
