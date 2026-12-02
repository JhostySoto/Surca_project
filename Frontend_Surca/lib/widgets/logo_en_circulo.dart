import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import 'surca_logo.dart';

/// El logo dentro de su círculo crema, con las mismas medidas en toda la app.
/// Con [circulo] y [armado] se puede animar su aparición.
class LogoEnCirculo extends StatelessWidget {
  const LogoEnCirculo({
    super.key,
    required this.diametro,
    this.armado,
    this.circulo = kAlwaysCompleteAnimation,
  });

  final double diametro;
  final Animation<double>? armado;
  final Animation<double> circulo;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: diametro,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ScaleTransition(
            scale: circulo,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: ColoresMarca.crema,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: ColoresMarca.sombraLogo,
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: SizedBox.expand(),
            ),
          ),
          // Las piezas solo se ven al entrar en el círculo.
          ClipOval(
            child: SizedBox.expand(
              child: Center(
                // Medidas del diseño: el dibujo ocupa casi todo el ancho y va
                // un poco más abajo del centro, siguiendo la curva del campo.
                child: Transform.translate(
                  offset: Offset(0, diametro * 0.0385),
                  child: SurcaLogo(width: diametro * 0.878, armado: armado),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
