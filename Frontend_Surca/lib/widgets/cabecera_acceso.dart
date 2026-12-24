import 'package:flutter/material.dart';

import 'adornos_bienvenida.dart';
import 'estilo_acceso.dart';
import 'logo_en_circulo.dart';
import '../l10n/textos.dart';

/// Parte de arriba del ingreso: título, frase y el logo.
class CabeceraAcceso extends StatelessWidget {
  const CabeceraAcceso({
    super.key,
    required this.avance,
    required this.registro,
    this.conVolver = false,
    this.botones = const [],
  });

  /// 0 es iniciar sesión y 1 es crear cuenta.
  final Animation<double> avance;
  final bool registro;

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
    return Column(
      children: [
        SizedBox(height: arriba + 14),
        _barra(context),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 46),
          child: TituloAcceso(registro: registro),
        ),
        const SizedBox(height: 8),
        // En el registro el logo se achica para dar espacio.
        AnimatedBuilder(
          animation: avance,
          builder: (context, _) {
            final diametro =
                112 - 24 * Curves.easeInOut.transform(avance.value);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: LogoEnCirculo(diametro: diametro),
            );
          },
        ),
      ],
    );
  }
}

/// Saludo del ingreso o del registro; al cambiar, uno releva al otro.
class TituloAcceso extends StatelessWidget {
  const TituloAcceso({
    super.key,
    required this.registro,
    this.sencillo = false,
  });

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
      titulo: registro
          ? context.textos.accesoUnete
          : sencillo
          ? context.textos.saludoProductor
          : context.textos.accesoHolaDeNuevo,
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
  });

  final String titulo;
  final String frase;
  final bool sencillo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: sencillo
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center,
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
                fontSize: sencillo ? 26 : 30,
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
        textAlign: sencillo ? TextAlign.start : TextAlign.center,
        style: TextStyle(
          fontSize: sencillo ? 14 : 16,
          color: sencillo
              ? EstiloAcceso.de(context).textoSuave
              : EstiloAcceso.de(context).marron,
        ),
      ),
    ],
  );
}
