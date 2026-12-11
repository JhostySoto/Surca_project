import 'package:flutter/material.dart';

import '../data/entrega_ejemplo.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/boton_grande.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/cobro/resumen_cobro.dart';
import '../l10n/traductor.dart';

/// Lo último que ve el comprador antes de aceptar la compra: qué paga, el
/// envío, el total y cómo piensa pagar al recibir. Devuelve true si confirma.
///
/// El envío y la forma de pago son simulados: todavía no se guardan en el
/// pedido ni se cobra nada desde la app.
class ResumenCompraScreen extends StatefulWidget {
  const ResumenCompraScreen({
    super.key,
    required this.filas,
    required this.subtotalCentavos,
    this.avisos = const [],
  });

  /// Cada producto con su precio.
  final List<FilaCobro> filas;
  final int subtotalCentavos;

  /// Textos extra, por ejemplo cuántos productores participan.
  final List<String> avisos;

  @override
  State<ResumenCompraScreen> createState() => _ResumenCompraScreenState();
}

class _ResumenCompraScreenState extends State<ResumenCompraScreen> {
  MetodoPago _metodo = MetodoPago.efectivo;
  final _pagaCon = TextEditingController();

  int get _total => widget.subtotalCentavos + costoEnvioSimuladoCentavos;

  @override
  void dispose() {
    _pagaCon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Resumen de tu compra'.tr)),
      body: Centrado(
        ancho: 640,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: _pagaCon,
                  builder: (context, _) => ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      TarjetaResumenCobro(
                        titulo: 'Lo que vas a pagar'.tr,
                        filas: [
                          ...widget.filas,
                          (
                            etiqueta: 'Costo de envío (simulado)'.tr,
                            centavos: costoEnvioSimuladoCentavos,
                          ),
                        ],
                        totalCentavos: _total,
                      ),
                      for (final aviso in widget.avisos)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            aviso,
                            textAlign: TextAlign.center,
                            style: tema.bodyMedium!.copyWith(
                              fontSize: 15,
                              color: colores.secondary,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Text(
                        '¿Cómo vas a pagar al recibir?'.tr,
                        style: tema.titleMedium!.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SelectorMetodoPago(
                        valor: _metodo,
                        alCambiar: (m) => setState(() => _metodo = m),
                        detalleEfectivo: detalleVuelto(_pagaCon.text, _total),
                      ),
                      if (_metodo == MetodoPago.efectivo)
                        CampoEfectivo(
                          controlador: _pagaCon,
                          totalCentavos: _total,
                          etiqueta: '¿Con cuánto vas a pagar? (opcional)'.tr,
                          etiquetaVuelto: 'Tu vuelto'.tr,
                        )
                      else
                        Text(
                          'Pagas cuando el repartidor llegue con tu pedido.'.tr,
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
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Column(
                  children: [
                    BotonGrande(
                      texto: 'Confirmar compra'.tr,
                      icono: Icons.check_rounded,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    // En computadora basta con la flecha de arriba.
                    if (!RielCatalogo.deComputadora(context))
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(
                          'Volver'.tr,
                          style: const TextStyle(fontSize: 17),
                        ),
                      ),
                    Text(
                      'Envío y forma de pago simulados: no se cobra desde '
                              'la app.'
                          .tr,
                      textAlign: TextAlign.center,
                      style: tema.bodySmall!.copyWith(
                        fontSize: 12,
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
