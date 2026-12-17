import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../l10n/textos.dart';

/// Interruptor entre iniciar sesión y crear cuenta. La pastilla verde se desliza
/// de un lado a otro y se estira un poco en el camino.
class SelectorAcceso extends StatelessWidget {
  const SelectorAcceso({
    super.key,
    required this.avance,
    required this.registro,
    required this.alCambiar,
  });

  /// 0 es iniciar sesión y 1 es crear cuenta.
  final Animation<double> avance;
  final bool registro;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: ColoresMarca.marron,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: ColoresMarca.sombraSuave,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: AnimatedBuilder(
        animation: avance,
        builder: (context, _) {
          final t = Curves.easeInOutCubic.transform(avance.value);
          return Stack(
            children: [
              Align(
                alignment: Alignment(2 * t - 1, 0),
                child: FractionallySizedBox(
                  widthFactor: 0.5 + 0.12 * math.sin(math.pi * t),
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ColoresMarca.verdeOscuro,
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _lado(context.textos.accesoIniciarSesion, false, 1 - t),
                  _lado(context.textos.accesoCrearCuenta, true, t),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _lado(String texto, bool esRegistro, double activo) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: registro == esRegistro,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => alCambiar(esRegistro),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texto,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    // Sobre marrón o sobre verde, el texto va claro.
                    color: Color.lerp(
                      ColoresMarca.crema.withValues(alpha: 0.9),
                      ColoresMarca.blanco,
                      activo,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
