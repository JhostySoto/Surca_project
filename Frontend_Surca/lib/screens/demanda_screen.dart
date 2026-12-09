import 'package:flutter/material.dart';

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

/// Predicción para el productor: demanda de las próximas dos semanas
/// (GET /api/demanda?producto=&semanas=2).
class DemandaScreen extends StatefulWidget {
  const DemandaScreen({super.key, this.api});

  static const ruta = '/demanda';

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  /// Abre Predicción con la API que le pasa Mi catálogo (arguments de la ruta).
  static Widget desdeRuta(BuildContext context) => DemandaScreen(
    api: ModalRoute.of(context)?.settings.arguments as ApiSimulada?,
  );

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Predicción'),
        actions: const [BotonSalir()],
      ),
      body: SafeArea(
        child: _productos.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Publica un producto para ver su predicción.',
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
                        labelText: 'Producto',
                        border: OutlineInputBorder(),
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
                      textoCarga: 'Calculando la demanda…',
                      tituloVacio: 'Todavía no hay estimación',
                      textoVacio: 'Se necesitan más ventas de este producto para calcularla.',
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
