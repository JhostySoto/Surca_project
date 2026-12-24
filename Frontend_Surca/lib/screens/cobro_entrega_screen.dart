import 'package:flutter/material.dart';

import '../data/carrito.dart';
import '../data/entrega_ejemplo.dart';
import '../l10n/traductor.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/boton_grande.dart';

/// El repartidor llegó: ve si tiene que cobrar y confirma la entrega con un
/// toque. La forma de pago ya la eligió el comprador, así que aquí no se
/// escribe nada. Devuelve true al confirmar. Es una vista simulada.
class CobroEntregaScreen extends StatelessWidget {
  const CobroEntregaScreen({super.key, required this.entrega});

  final EntregaSimulada entrega;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final cobra = entrega.seCobraAlEntregar;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            Text('Confirmar entrega'.tr),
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
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: colores.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colores.outlineVariant,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            cobra
                                ? Icons.payments_outlined
                                : Icons.check_circle_rounded,
                            size: 48,
                            color: colores.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            cobra
                                ? 'Cobra en efectivo'.tr
                                : 'Pagado por transferencia'.tr,
                            textAlign: TextAlign.center,
                            style: tema.titleMedium!.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: colores.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cobra
                                ? dinero(entrega.totalCentavos)
                                : 'No cobres nada al cliente.'.tr,
                            textAlign: TextAlign.center,
                            style: cobra
                                ? tema.headlineSmall!.copyWith(
                                    fontSize: 44,
                                    fontWeight: FontWeight.w800,
                                    color: colores.primary,
                                  )
                                : tema.bodyLarge!.copyWith(
                                    fontSize: 16,
                                    color: colores.secondary,
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      entrega.cliente,
                      textAlign: TextAlign.center,
                      style: tema.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      entrega.destino,
                      textAlign: TextAlign.center,
                      style: tema.bodyMedium!.copyWith(
                        color: colores.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  children: [
                    BotonGrande(
                      texto: 'Confirmar entrega'.tr,
                      icono: Icons.check_rounded,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Datos simulados: no se cobra dinero real.'.tr,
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
