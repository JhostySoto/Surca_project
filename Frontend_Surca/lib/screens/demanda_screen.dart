import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/almacen_productos.dart';
import '../data/productos_ejemplo.dart';
import '../data/servicio_cuentas.dart';
import '../models/demanda.dart';
import '../models/producto.dart';
import '../widgets/boton_salir.dart';
import '../widgets/carga_datos.dart';
import '../widgets/resultado_demanda.dart';
import '../widgets/selector_modo.dart';

/// Predicción para el productor: demanda de las próximas dos semanas
/// (GET /api/demanda?producto=&semanas=2).
class DemandaScreen extends StatefulWidget {
  const DemandaScreen({super.key, required this.api});

  static const ruta = '/demanda';

  /// La recibe de quien abre la pantalla, para que Mi catálogo y Predicción
  /// usen el mismo servicio (y su mismo modo de prueba). La pantalla no crea
  /// su propia API.
  final ApiSimulada api;

  /// Constructor de la ruta con nombre: la API llega como argumento.
  static Widget desdeRuta(BuildContext context) => DemandaScreen(
    api:
        ModalRoute.of(context)?.settings.arguments as ApiSimulada? ??
        ApiSimulada(),
  );

  @override
  State<DemandaScreen> createState() => _DemandaScreenState();
}

class _DemandaScreenState extends State<DemandaScreen> {
  ApiSimulada get _api => widget.api;

  // Los productos de muestra y los que publicó este productor.
  late final List<Producto> _productos = [
    ...productosEjemplo,
    ...AlmacenProductos.instancia.de(
      ServicioCuentas.instancia.usuarioActual?.correo ?? '',
    ),
  ];

  late String _productoId = _productos.first.id;

  // Al cambiar este número se vuelve a pedir la información.
  int _version = 0;

  void _cambiarModo(ModoSimulado modo) {
    setState(() {
      _api.modo = modo;
      _version++;
    });
  }

  void _elegirProducto(String? id) {
    if (id == null || id == _productoId) return;
    setState(() {
      _productoId = id;
      _version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Predicción'),
        actions: [
          SelectorModo(actual: _api.modo, alElegir: _cambiarModo),
          const BotonSalir(),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: DropdownButtonFormField<String>(
                initialValue: _productoId,
                // Ocupa todo el ancho y corta los nombres largos con letra grande.
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Producto',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
                ),
                items: [
                  for (final p in _productos)
                    DropdownMenuItem(
                      value: p.id,
                      child: Text(p.nombre, overflow: TextOverflow.ellipsis),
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
                textoCarga: 'Calculando la demanda…',
                tituloVacio: 'Todavía no hay estimación',
                textoVacio:
                    'Se necesitan más ventas de este producto para calcularla.',
                conDatos: (context, demanda) => ResultadoDemanda(
                  demanda: demanda!,
                  disponibles: _api.disponibles(
                    _productos.firstWhere((p) => p.id == _productoId),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
