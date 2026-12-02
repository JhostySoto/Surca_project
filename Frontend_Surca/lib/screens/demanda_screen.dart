import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/almacen_productos.dart';
import '../data/productos_ejemplo.dart';
import '../data/servicio_cuentas.dart';
import '../models/demanda.dart';
import '../models/producto.dart';
import '../theme/app_theme.dart';
import '../widgets/boton_salir.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/cabecera_desplazable.dart';
import '../widgets/carga_datos.dart';
import '../widgets/resultado_demanda.dart';
import '../widgets/selector_modo.dart';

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
      body: AnchoMaximo(
        child: SafeArea(
          top: false,
          child: CabeceraDesplazable(
            cabecera: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _productoId,
                decoration: InputDecoration(
                  labelText: 'Producto',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: SurcaColors.blanco,
                ),
                items: [
                  for (final p in _productos)
                    DropdownMenuItem(value: p.id, child: Text(p.nombre)),
                ],
                onChanged: _elegirProducto,
              ),
            ),
            cuerpo: CargaDatos<DemandaEstimada?>(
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
        ),
      ),
    );
  }
}
