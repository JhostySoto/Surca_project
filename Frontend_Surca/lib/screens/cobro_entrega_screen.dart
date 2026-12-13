import 'package:flutter/material.dart';

import '../widgets/aviso_flotante.dart';

import '../data/carrito.dart';
import '../data/entrega_ejemplo.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/boton_grande.dart';
import '../widgets/cobro/resumen_cobro.dart';
import '../l10n/traductor.dart';

/// El repartidor llegó: cobra el pedido y registra la entrega. Devuelve true
/// al registrar. Es una vista simulada: no se mueve dinero real.
class CobroEntregaScreen extends StatefulWidget {
  const CobroEntregaScreen({super.key, required this.entrega});

  final EntregaSimulada entrega;

  @override
  State<CobroEntregaScreen> createState() => _CobroEntregaScreenState();
}

class _CobroEntregaScreenState extends State<CobroEntregaScreen> {
  MetodoPago _metodo = MetodoPago.efectivo;
  final _recibido = TextEditingController();

  @override
  void dispose() {
    _recibido.dispose();
    super.dispose();
  }

  bool get _puedeRegistrar {
    if (_metodo != MetodoPago.efectivo) return true;
    final recibido = centavosDeTexto(_recibido.text);
    return recibido != null && recibido >= widget.entrega.totalCentavos;
  }

  void _registrar() {
    if (!_puedeRegistrar) {
      mostrarAvisoFlotante(
        context,
        'Escribe cuánto te entregó el cliente'.tr,
        tipo: TipoAviso.error,
      );
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final entrega = widget.entrega;
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            Text('Cobro de pedido'.tr),
            Text(
              'Pedido #{0}'.trCon([entrega.numero]),
              style: tema.bodyMedium!.copyWith(color: colores.secondary),
            ),
          ],
        ),
      ),
      body: Centrado(
        ancho: 640,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: _recibido,
                  builder: (context, _) => ListView(
                    // En el teléfono, deslizar cierra el teclado.
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(16),
                    children: [
                      TarjetaResumenCobro(
                        filas: [
                          (
                            etiqueta: 'Productos:'.tr,
                            centavos: entrega.productosCentavos,
                          ),
                          (
                            etiqueta: 'Costo de envío:'.tr,
                            centavos: entrega.envioCentavos,
                          ),
                        ],
                        totalCentavos: entrega.totalCentavos,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Método de pago'.tr,
                        style: tema.titleMedium!.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SelectorMetodoPago(
                        valor: _metodo,
                        alCambiar: (m) => setState(() => _metodo = m),
                        detalleEfectivo: detalleVuelto(
                          _recibido.text,
                          entrega.totalCentavos,
                        ),
                      ),
                      if (_metodo == MetodoPago.efectivo)
                        CampoEfectivo(
                          controlador: _recibido,
                          totalCentavos: entrega.totalCentavos,
                        )
                      else
                        Text(
                          _metodo == MetodoPago.qr
                              ? 'Muestra el QR al cliente y espera su '
                                        'confirmación.'
                                    .tr
                              : 'Revisa que la transferencia haya llegado '
                                        'antes de entregar.'
                                    .tr,
                          style: tema.bodyMedium!.copyWith(
                            fontSize: 15,
                            color: colores.secondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  children: [
                    BotonGrande(
                      texto: 'Registrar cobro y entrega'.tr,
                      icono: Icons.check_rounded,
                      onPressed: _registrar,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Datos simulados: no se cobra dinero real. Total {0}.'
                          .trCon([dinero(entrega.totalCentavos)]),
                      textAlign: TextAlign.center,
                      style: tema.bodySmall!.copyWith(
                        fontSize: 13,
                        color: colores.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
