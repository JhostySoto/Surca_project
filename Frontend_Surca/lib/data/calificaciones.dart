import 'package:flutter/foundation.dart';

import '../models/pedido.dart';
import 'api_simulada.dart';
import 'nube/nube.dart';
import 'servicio_cuentas.dart';

/// El promedio de un productor y cuántas personas opinaron.
typedef Promedio = ({double promedio, int total});

/// Las estrellas de los productores. Con la API vienen del servidor; sin ella
/// viven SOLO EN MEMORIA y son simuladas.
class Calificaciones extends ChangeNotifier {
  Calificaciones._();

  static final instancia = Calificaciones._();

  Map<String, Promedio> _promedios = {};
  Map<String, int> _mias = {};

  /// Sin la API: lo que puso cada cuenta (correo y productor).
  final Map<(String, String), int> _locales = {};

  /// Null mientras nadie haya calificado a ese productor.
  Promedio? de(String productor) => _promedios[productor];

  /// Las estrellas que puso la persona de la sesión, o 0.
  int mias(String productor) => _mias[productor] ?? 0;

  bool get hayAlguna => _promedios.isNotEmpty;

  /// Trae las estrellas. Si falla se queda con lo que había: son un extra y no
  /// deben tapar el catálogo con un error.
  Future<void> cargar() async {
    // Se llama al abrir una pantalla: se espera a que termine de dibujarse
    // antes de avisar a quien escucha.
    await Future<void>.value();
    // Sin cuenta el servidor no responde.
    if (ServicioCuentas.instancia.usuarioActual == null) return;
    final nube = Nube.instancia;
    if (nube is NubeConCalificaciones) {
      try {
        final datos = await nube.leerCalificaciones();
        _promedios = datos.promedios;
        _mias = datos.mias;
      } on ApiException {
        return;
      }
    } else {
      _recalcular();
    }
    notifyListeners();
  }

  /// Guarda las estrellas del productor de un pedido ya entregado.
  Future<void> calificar(Pedido pedido, int estrellas) async {
    final nube = Nube.instancia;
    if (nube is NubeConCalificaciones) {
      await nube.calificarPedido(pedido.id, estrellas);
      _mias = {..._mias, pedido.productor: estrellas};
      notifyListeners();
      await cargar();
    } else {
      final correo = ServicioCuentas.instancia.usuarioActual?.correo;
      if (correo == null) return;
      _locales[(correo, pedido.productor)] = estrellas;
      _recalcular();
      notifyListeners();
    }
  }

  void _recalcular() {
    final correo = ServicioCuentas.instancia.usuarioActual?.correo;
    final porProductor = <String, List<int>>{};
    for (final e in _locales.entries) {
      (porProductor[e.key.$2] ??= []).add(e.value);
    }
    _promedios = {
      for (final e in porProductor.entries)
        e.key: (
          promedio: e.value.reduce((a, b) => a + b) / e.value.length,
          total: e.value.length,
        ),
    };
    _mias = {
      for (final e in _locales.entries)
        if (e.key.$1 == correo) e.key.$2: e.value,
    };
  }

  /// Borra todo. Lo usan las pruebas.
  void limpiar() {
    _promedios = {};
    _mias = {};
    _locales.clear();
  }
}
