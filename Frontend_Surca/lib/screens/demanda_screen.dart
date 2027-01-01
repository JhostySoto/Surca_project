import 'package:flutter/material.dart';

import '../data/unidades.dart';
import '../widgets/consumo_loja.dart';

import '../data/api_simulada.dart';
import '../data/almacen_productos.dart';
import '../data/nube/nube.dart';
import '../data/productos_ejemplo.dart';
import '../data/servicio_cuentas.dart';
import '../models/demanda.dart';
import '../models/producto.dart';
import '../widgets/boton_salir.dart';
import '../widgets/carga_datos.dart';
import '../widgets/resultado_demanda.dart';
import '../widgets/ancho_maximo.dart';
import '../l10n/traductor.dart';

/// Predicción para el productor: demanda de las próximas dos semanas
/// (GET /api/demanda?producto=&semanas=2).
class DemandaScreen extends StatefulWidget {
  const DemandaScreen({super.key, this.api});

  static const ruta = '/demanda';

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<DemandaScreen> createState() => _DemandaScreenState();
}

class _DemandaScreenState extends State<DemandaScreen> {
  late final ApiSimulada _api = widget.api ?? ApiSimulada();

  // Los productos de muestra y los que publicó este productor. Con la API solo
  // los suyos.
  late final List<Producto> _productos = [
    if (Nube.instancia is! NubeConPedidos) ...productosEjemplo,
    ...AlmacenProductos.instancia.de(
      ServicioCuentas.instancia.usuarioActual?.correo ?? '',
    ),
  ];

  late String _productoId = _productos.isEmpty ? '' : _productos.first.id;

  // Al cambiar este número se vuelve a pedir la información.
  int _version = 0;

  void _elegirProducto(String? id) {
    if (id == null || id == _productoId) return;
    setState(() {
      _productoId = id;
      _version++;
    });
  }

  /// Lo que hay en la unidad principal, sumando la otra presentación cuando
  /// las dos son de peso.
  int _existencias(Producto producto) {
    var total = _api.disponibles(producto);
    final base = librasPorUnidad[producto.unidad];
    if (base == null) return total;
    for (final otra in producto.opciones) {
      final libras = librasPorUnidad[otra.unidad];
      if (otra.id != producto.id && libras != null) {
        total += (_api.disponibles(otra) * libras / base).floor();
      }
    }
    return total;
  }

  void _verConsumo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Lo que más se consume en Loja'.tr),
        content: const SizedBox(
          width: 480,
          child: SingleChildScrollView(child: ConsumoLoja()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cerrar'.tr),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: FilledButton.icon(
                key: const Key('ver_consumo'),
                onPressed: _verConsumo,
                icon: const Icon(Icons.bar_chart_rounded),
                label: Text('¿Qué se consume más?'.tr),
              ),
            ),
          ),
        ),
      ),
      appBar: AppBar(
        title: Text('Predicción'.tr),
        actions: const [BotonSalir()],
      ),
      body: Centrado(
        ancho: 720,
        child: SafeArea(
          child: _productos.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Publica un producto para ver su predicción.'.tr,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: DropdownButtonFormField<String>(
                        initialValue: _productoId,
                        // Ocupa todo el ancho y corta los nombres largos con letra grande.
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Producto'.tr,
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerLow,
                        ),
                        items: [
                          for (final p in _productos)
                            DropdownMenuItem(
                              value: p.id,
                              child: Text(
                                p.nombre,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: _elegirProducto,
                      ),
                    ),
                    Expanded(
                      child: CargaDatos<DemandaEstimada?>(
                        key: ValueKey(_version),
                        cargar: () => _api.obtenerDemanda(_productoId),
                        estaVacio: (demanda) =>
                            demanda == null || demanda.semanas.isEmpty,
                        textoCarga: 'Calculando la demanda…'.tr,
                        tituloVacio: 'Todavía no hay estimación'.tr,
                        textoVacio: 'Por ahora solo se estima para algunos productos o cuando llevas 8 semanas vendiéndolo.'
                            .tr,
                        conDatos: (context, demanda) => ResultadoDemanda(
                          demanda: demanda!,
                          disponibles: _existencias(
                            _productos.firstWhere((p) => p.id == _productoId),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
