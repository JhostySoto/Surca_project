import 'package:flutter/material.dart';

import 'adornos_bienvenida.dart';
import 'estilo_acceso.dart';
import 'logo_en_circulo.dart';
import '../l10n/textos.dart';
import '../l10n/traductor.dart';

/// Parte de arriba del ingreso y del registro: el logo y el saludo.
class CabeceraAcceso extends StatelessWidget {
  const CabeceraAcceso({
    super.key,
    required this.registro,
    this.conVolver = false,
    this.botones = const [],
    this.separacion = 0,
  });

  final bool registro;

  /// Aire extra entre el saludo y lo que sigue, si la pantalla es alta.
  final double separacion;

  /// Solo cuando hay a dónde regresar: quien explora sin cuenta.
  final bool conVolver;

  /// Botones de arriba, juntos a la derecha.
  final List<Widget> botones;

  @override
  Widget build(BuildContext context) =>
      _contenido(context, MediaQuery.paddingOf(context).top);

  /// La fila de arriba: la flecha (si hace falta) y los botones.
  Widget _barra(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 44),
    child: SizedBox(
      height: 48,
      child: Row(
        children: [
          if (conVolver)
            // Con fondo, para que se vea sobre las hojas.
            BackButton(
              color: EstiloAcceso.de(context).verde,
              style: IconButton.styleFrom(
                backgroundColor: EstiloAcceso.de(context).tarjeta,
              ),
            ),
          const Spacer(),
          ...botones,
        ],
      ),
    ),
  );

  Widget _contenido(BuildContext context, double arriba) {
    return Padding(
      padding: EdgeInsets.only(top: arriba + 4, bottom: 10 + separacion),
      child: Column(
        children: [
          // Los botones arriba, en su propia fila, y el logo debajo.
          _barra(context),
          const SizedBox(height: 6),
          const LogoEnCirculo(diametro: 74),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 46),
            child: TituloAcceso(
              registro: registro,
              sencillo: true,
              centrar: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Saludo del ingreso o del registro; al cambiar, uno releva al otro.
class TituloAcceso extends StatelessWidget {
  const TituloAcceso({
    super.key,
    required this.registro,
    this.sencillo = false,
    this.centrar = false,
  });

  /// Al centro aunque sea el registro, como en el teléfono.
  final bool centrar;

  final bool registro;

  /// Sin hojas, a la izquierda y con letra simple, para computadora.
  final bool sencillo;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 300),
    // El título anterior se va antes de que llegue el nuevo.
    switchInCurve: const Interval(0.4, 1, curve: Curves.easeOut),
    switchOutCurve: const Interval(0.5, 1),
    transitionBuilder: (child, animacion) => FadeTransition(
      opacity: animacion,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(animacion),
        child: child,
      ),
    ),
    child: _Titulo(
      key: ValueKey(registro),
      sencillo: sencillo,
      compacto: centrar,
      centrado: centrar || !sencillo || !registro,
      titulo: registro ? context.textos.accesoUnete : '¡Bienvenido!'.tr,
      frase: registro
          ? context.textos.accesoSeParte
          : context.textos.accesoBuenoVerte,
    ),
  );
}

class _Titulo extends StatelessWidget {
  const _Titulo({
    super.key,
    required this.titulo,
    required this.frase,
    required this.sencillo,
    required this.centrado,
    this.compacto = false,
  });

  /// Letra más pequeña, para que en el teléfono quepa todo.
  final bool compacto;

  final bool centrado;
  final String titulo;
  final String frase;
  final bool sencillo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: centrado
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!sencillo) ...[
              HojaSuelta(
                angulo: 3.9,
                tamano: 22,
                color: EstiloAcceso.de(context).verde,
              ),
              const SizedBox(width: 10),
            ],
            Text(
              titulo,
              style: TextStyle(
                fontFamily: sencillo ? null : 'NotoSerif',
                fontSize: compacto
                    ? 22
                    : sencillo
                    ? 26
                    : 30,
                height: 1.2,
                fontWeight: FontWeight.w700,
                color: sencillo
                    ? EstiloAcceso.de(context).verde
                    : EstiloAcceso.de(context).verde,
              ),
            ),
            if (!sencillo) ...[
              const SizedBox(width: 10),
              HojaSuelta(
                angulo: -0.75,
                tamano: 22,
                color: EstiloAcceso.de(context).verde,
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 2),
      Text(
        frase,
        textAlign: centrado ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          fontSize: compacto
              ? 13
              : sencillo
              ? 14
              : 16,
          color: sencillo
              ? EstiloAcceso.de(context).textoSuave
              : EstiloAcceso.de(context).marron,
        ),
      ),
    ],
  );
}
