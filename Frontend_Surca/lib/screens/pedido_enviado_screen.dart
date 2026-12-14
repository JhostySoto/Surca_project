import 'package:flutter/material.dart';

import '../data/carrito.dart';
import '../models/pedido.dart';
import '../widgets/boton_grande.dart';
import '../widgets/cesta_alimentos.dart';
import '../widgets/ancho_maximo.dart';
import '../l10n/traductor.dart';

/// Confirmación después de pedir: la cesta salta, se llena de alimentos y
/// aparece el resumen. Al cerrarse devuelve `true` si la persona quiere ver sus pedidos.
class PedidoEnviadoScreen extends StatefulWidget {
  const PedidoEnviadoScreen({super.key, required this.pedidos});

  final List<Pedido> pedidos;

  @override
  State<PedidoEnviadoScreen> createState() => _PedidoEnviadoScreenState();
}

class _PedidoEnviadoScreenState extends State<PedidoEnviadoScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: CestaAlimentos.duracion,
  );

  /// El texto aparece cuando la cesta ya casi se acomodó.
  late final Animation<double> _texto = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.66, 0.94, curve: Curves.easeOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final total = widget.pedidos.fold(0, (s, p) => s + p.totalCentavos);
    final productores = {for (final p in widget.pedidos) p.productor}.length;
    return Scaffold(
      body: Centrado(
        ancho: 560,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CestaAlimentos(avance: _controller),
                        FadeTransition(
                          opacity: _texto,
                          child: Column(
                            children: [
                              const SizedBox(height: 12),
                              Text(
                                '¡Pedido enviado!'.tr,
                                style: tema.headlineMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                productores > 1
                                    ? 'Cada productor revisará y confirmará su parte.'
                                          .tr
                                    : 'El productor lo revisará y lo confirmará.'
                                          .tr,
                                textAlign: TextAlign.center,
                                style: tema.titleMedium,
                              ),
                              const SizedBox(height: 20),
                              _resumen(total),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  children: [
                    BotonGrande(
                      texto: 'Ver mis pedidos'.tr,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(
                        'Seguir comprando'.tr,
                        style: const TextStyle(fontSize: 18),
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

  Widget _resumen(int total) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final linea = tema.bodyLarge!.copyWith(
      fontSize: 16,
      color: colores.secondary,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        children: [
          for (final productor in {
            for (final p in widget.pedidos) p.productor,
          }) ...[
            if (productor.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    productor,
                    style: linea.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
                    ),
                  ),
                ),
              ),
            for (final p in widget.pedidos.where(
              (p) => p.productor == productor,
            ))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${p.producto} · ${p.cantidad} (${p.unidad.tr})',
                        style: linea,
                      ),
                    ),
                    Text(dinero(p.totalCentavos), style: linea),
                  ],
                ),
              ),
          ],
          Divider(color: colores.outlineVariant),
          Text(
            'Total {0}'.trCon([dinero(total)]),
            style: tema.headlineSmall!.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
        ],
      ),
    );
  }
}
