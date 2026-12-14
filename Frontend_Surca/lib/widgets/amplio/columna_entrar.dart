import 'package:flutter/material.dart';

import '../../recursos/rutas.dart';
import '../../tema/tema_app.dart';
import '../../theme/app_theme.dart';
import '../../l10n/traductor.dart';

/// Columna derecha de la bienvenida en computadora: entrar con cuenta, mirar
/// sin ella o registrarse como repartidor.
///
/// El fondo crema está desde el primer momento; solo el contenido aparece
/// siguiendo [entrada], a la par del paisaje de la izquierda.
class ColumnaEntrar extends StatelessWidget {
  const ColumnaEntrar({
    super.key,
    required this.entrada,
    required this.alIniciar,
    required this.alExplorar,
    required this.alRepartidor,
  });

  final Animation<double> entrada;

  /// Recibe el contexto del botón: la gota del ingreso nace desde él.
  final ValueChanged<BuildContext> alIniciar;
  final VoidCallback alExplorar;
  final VoidCallback alRepartidor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SurcaFijos.crema,
      child: AnimatedBuilder(
        animation: entrada,
        // Mientras no se ve, tampoco se puede tocar.
        builder: (context, child) =>
            IgnorePointer(ignoring: entrada.value < 0.5, child: child),
        child: FadeTransition(
          opacity: entrada,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              // Con la ventana baja se achica para que todo entre.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: 360, child: _contenido(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _contenido(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final nota = tema.bodyMedium!.copyWith(
      fontSize: 13,
      color: ColoresMarca.tinta.withValues(alpha: 0.72),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Canasta(),
        const SizedBox(height: 12),
        Text(
          '¡Bienvenido!'.tr,
          textAlign: TextAlign.center,
          style: tema.displaySmall!.copyWith(
            fontFamily: 'NotoSerif',
            fontSize: 46,
            fontWeight: FontWeight.w700,
            color: SurcaFijos.verdeOscuro,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Conecta con el campo lojano y compra fresco directo del productor'
              .tr,
          textAlign: TextAlign.center,
          style: tema.bodyLarge!.copyWith(
            fontSize: 17,
            color: ColoresMarca.tinta,
          ),
        ),
        const SizedBox(height: 26),
        Builder(
          builder: (boton) => _Boton(
            color: SurcaFijos.verdeOscuro,
            icono: Icons.person_outline_rounded,
            texto: 'Iniciar sesión'.tr,
            conFlecha: true,
            alPulsar: () => alIniciar(boton),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'o explora sin cuenta'.tr,
                style: nota.copyWith(fontSize: 14),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 18),
        _Boton(
          color: ColoresMarca.marron,
          icono: Icons.storefront_outlined,
          texto: 'Explorar productos'.tr,
          alPulsar: alExplorar,
        ),
        const SizedBox(height: 22),
        // Con letra grande baja de línea en vez de salirse.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Icon(
              Icons.pedal_bike_rounded,
              size: 18,
              color: ColoresMarca.marron,
            ),
            const SizedBox(width: 6),
            Text('¿Eres repartidor?'.tr, style: nota),
            TextButton(
              onPressed: alRepartidor,
              style: TextButton.styleFrom(
                foregroundColor: ColoresMarca.marron,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: Text(
                'Regístrate aquí'.tr,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// La canasta del logo, sin los surcos de abajo.
class _Canasta extends StatelessWidget {
  const _Canasta();

  static const _piezas = [
    'hoja_izquierda',
    'hoja_centro',
    'rabano',
    'manzana',
    'botella',
    'canasta',
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          // Se corta lo vacío que queda debajo de la canasta.
          heightFactor: 0.68,
          child: SizedBox(
            width: 128,
            height: 128 * 330 / 379,
            child: Stack(
              fit: StackFit.expand,
              children: [
                for (final pieza in _piezas)
                  Image.asset(
                    Rutas.piezaLogo(pieza),
                    filterQuality: FilterQuality.medium,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Boton extends StatelessWidget {
  const _Boton({
    required this.color,
    required this.icono,
    required this.texto,
    required this.alPulsar,
    this.conFlecha = false,
  });

  final Color color;
  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;
  final bool conFlecha;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: alPulsar,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: SurcaFijos.crema,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 22),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (conFlecha) ...[
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward_rounded, size: 22),
            ],
          ],
        ),
      ),
    );
  }
}
