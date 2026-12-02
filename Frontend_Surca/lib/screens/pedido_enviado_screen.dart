import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../widgets/boton_grande.dart';
import '../widgets/comprobante_pedido.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/cesta_alimentos.dart';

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
    return Scaffold(
      body: AnchoMaximo(
        child: SafeArea(
          // Se mide el alto libre. Con menos de 500 (teléfono acostado) los
          // botones se desplazan junto con el resto para no taparlo.
          child: LayoutBuilder(
            builder: (context, espacio) {
              final contenido = Column(
                children: [
                  CestaAlimentos(avance: _controller),
                  FadeTransition(
                    opacity: _texto,
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Text('¡Pedido enviado!', style: tema.headlineMedium),
                        const SizedBox(height: 8),
                        Text(
                          'El productor lo revisará y lo confirmará.',
                          textAlign: TextAlign.center,
                          style: tema.titleMedium,
                        ),
                        const SizedBox(height: 20),
                        ComprobantePedido(pedidos: widget.pedidos),
                      ],
                    ),
                  ),
                ],
              );
              final botones = Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  children: [
                    BotonGrande(
                      texto: 'Ver mis pedidos',
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text(
                        'Seguir comprando',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              );
              if (espacio.maxHeight < 500) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: contenido,
                      ),
                      botones,
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: contenido,
                      ),
                    ),
                  ),
                  botones,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
