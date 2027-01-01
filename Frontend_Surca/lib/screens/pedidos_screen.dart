import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/calificaciones.dart';
import '../data/entregas.dart';
import '../widgets/formulario_entrega.dart';
import '../models/demanda.dart';
import '../models/pedido.dart';
import '../widgets/amplio/pedidos_amplios.dart';
import '../widgets/avance_pedido.dart';
import '../widgets/estado_pago.dart';
import '../widgets/estrellas_productor.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/carga_datos.dart';
import '../widgets/grupo_pedidos.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/productor/encabezado_productor.dart';
import '../widgets/ancho_maximo.dart';
import '../l10n/traductor.dart';

/// Mis pedidos: historial del comprador (GET /api/pedidos).
class PedidosScreen extends StatefulWidget {
  const PedidosScreen({super.key, this.api, this.enPestana = false});

  /// Dentro de la barra de abajo no lleva flecha para volver.
  final bool enPestana;

  static const ruta = '/pedidos';

  /// Usa la API que mandó la pantalla anterior, para respetar su mismo estado.
  static PedidosScreen desdeRuta(BuildContext context) => PedidosScreen(
    api: ModalRoute.of(context)?.settings.arguments as ApiSimulada?,
  );

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  late final ApiSimulada _api = widget.api ?? ApiSimulada();

  /// Cambia al actualizar, para volver a pedir los pedidos.
  int _version = 0;

  /// Grupo que se ve en el teléfono. Se conserva al actualizar.
  GrupoPedidos _grupo = GrupoPedidos.activos;

  @override
  void initState() {
    super.initState();
    Calificaciones.instancia.cargar();
    Entregas.instancia.cargar();
  }

  Future<void> _actualizar() async {
    Calificaciones.instancia.cargar();
    Entregas.instancia.cargar();
    setState(() => _version++);
  }

  @override
  Widget build(BuildContext context) {
    // En computadora el título y las pestañas van dentro de la lista.
    final amplio = RielCatalogo.deComputadora(context);
    // En la barra de abajo el título va sobre el paisaje del fondo, si hay alto.
    final conPaisaje =
        !amplio && widget.enPestana && MediaQuery.sizeOf(context).height >= 500;
    final lista = CargaDatos<List<Pedido>>(
      key: ValueKey(_version),
      cargar: _api.obtenerPedidos,
      estaVacio: (pedidos) => pedidos.isEmpty,
      textoCarga: 'Cargando tus pedidos…'.tr,
      tituloVacio: 'Aún no tienes pedidos'.tr,
      textoVacio: 'Cuando hagas uno desde el catálogo, aparecerá aquí.'.tr,
      // Deslizar hacia abajo trae lo que el productor haya confirmado.
      conDatos: (context, pedidos) => amplio
          ? PedidosAmplios(pedidos: pedidos, alActualizar: _actualizar)
          : _listaTelefono(pedidos),
    );
    return Scaffold(
      backgroundColor: widget.enPestana ? Colors.transparent : null,
      appBar: conPaisaje || (amplio && widget.enPestana)
          ? null
          : AppBar(
              title: Text('Mis pedidos'.tr),
              backgroundColor: widget.enPestana ? Colors.transparent : null,
              automaticallyImplyLeading: !widget.enPestana,
              primary: !widget.enPestana,
            ),
      // SafeArea para que la lista no quede debajo de la muesca ni de la
      // barra de gestos, sobre todo con el teléfono acostado.
      body: Centrado(
        ancho: amplio ? double.infinity : 720,
        child: SafeArea(
          child: conPaisaje
              ? Column(
                  children: [
                    EncabezadoProductor(titulo: 'Mis pedidos'.tr),
                    Expanded(child: lista),
                  ],
                )
              : lista,
        ),
      ),
    );
  }

  /// Botones de grupo arriba y, debajo, los pedidos de ese grupo. En el
  /// historial van separados por mes.
  Widget _listaTelefono(List<Pedido> pedidos) {
    final visibles = _grupo.de(pedidos);
    final colores = Theme.of(context).colorScheme;
    return Column(
      children: [
        const SizedBox(height: 12),
        FiltroPedidos(
          valor: _grupo,
          pedidos: pedidos,
          alCambiar: (g) => setState(() => _grupo = g),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _actualizar,
            child: ListView(
              key: ValueKey(_grupo),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                if (visibles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 48),
                    child: Text(
                      _grupo.vacio,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, color: colores.secondary),
                    ),
                  )
                else if (_grupo.esHistorial)
                  for (final bloque in porMes(visibles)) ...[
                    TituloMes(bloque.mes),
                    for (final p in bloque.pedidos) ...[
                      _TarjetaPedido(pedido: p),
                      const SizedBox(height: 12),
                    ],
                  ]
                else
                  for (final p in visibles) ...[
                    _TarjetaPedido(pedido: p),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TarjetaPedido extends StatelessWidget {
  const _TarjetaPedido({required this.pedido});

  final Pedido pedido;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ImagenProducto(ruta: pedido.imagen, nombre: pedido.producto),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pedido.producto.tr,
                      style: tema.titleLarge!.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: colores.primary,
                      ),
                    ),
                    if (pedido.productor.isNotEmpty)
                      Text(
                        pedido.productor,
                        style: tema.bodyMedium!.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colores.secondary,
                        ),
                      ),
                    Text(
                      'Cantidad: {0} ({1}) · {2}'.trCon([
                        pedido.cantidad,
                        pedido.unidad.tr,
                        fechaCorta(pedido.creadoEn),
                      ]),
                      style: tema.bodyMedium!.copyWith(
                        fontSize: 15,
                        color: colores.secondary,
                      ),
                    ),
                    Text(
                      'Total {0}'.trCon([pedido.totalTexto]),
                      style: tema.titleMedium!.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: colores.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          EstadoPago(pedidoId: pedido.id),
          const SizedBox(height: 14),
          AvancePedido(estado: pedido.estado),
          CalificarProductor(pedido: pedido),
          EntregaDelPedido(pedido: pedido),
        ],
      ),
    );
  }
}
