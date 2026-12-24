import 'package:flutter/material.dart';

import '../../recursos/imagenes.dart';
import '../../tema/tema_app.dart';
import '../../theme/app_theme.dart';
import '../../l10n/textos.dart';
import '../estilo_acceso.dart';
import '../legal/enlaces_legales.dart';

/// Columna derecha de la bienvenida en computadora: entrar con cuenta, mirar
/// sin ella o registrarse como repartidor.
///
/// Toda la columna aparece siguiendo [entrada], a la par del paisaje de la
/// izquierda: antes deja ver la gota que cae al centro de la página.
class ColumnaEntrar extends StatelessWidget {
  const ColumnaEntrar({
    super.key,
    required this.entrada,
    required this.alIniciar,
    required this.alExplorar,
    required this.alRepartidor,
  });

  final Animation<double> entrada;

  final VoidCallback alIniciar;
  final VoidCallback alExplorar;
  final VoidCallback alRepartidor;

  @override
  Widget build(BuildContext context) {
    final paleta = EstiloAcceso.de(context);
    return AnimatedBuilder(
      animation: entrada,
      // Mientras no se ve, tampoco se puede tocar.
      builder: (context, child) =>
          IgnorePointer(ignoring: entrada.value < 0.5, child: child),
      child: FadeTransition(
        opacity: entrada,
        child: Material(
          color: paleta.fondo == PaletaAcceso.claro.fondo
              ? SurcaFijos.crema
              : paleta.tarjeta,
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
    final paleta = EstiloAcceso.de(context);
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final tinta = oscuro ? paleta.texto : ColoresMarca.tinta;
    final marron = oscuro ? const Color(0xFFD9B48E) : ColoresMarca.marron;
    final verde = oscuro ? paleta.verde : SurcaFijos.verdeOscuro;
    final nota = tema.bodyMedium!.copyWith(
      fontSize: 13,
      color: tinta.withValues(alpha: 0.72),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Canasta(),
        const SizedBox(height: 12),
        Text(
          context.textos.accesoBienvenido,
          textAlign: TextAlign.center,
          style: tema.displaySmall!.copyWith(
            fontFamily: 'NotoSerif',
            fontSize: 46,
            fontWeight: FontWeight.w700,
            color: verde,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.textos.accesoConecta,
          textAlign: TextAlign.center,
          style: tema.bodyLarge!.copyWith(fontSize: 17, color: tinta),
        ),
        const SizedBox(height: 26),
        _Boton(
          color: verde,
          sobre: oscuro ? paleta.sobreVerde : SurcaFijos.crema,
          icono: Icons.person_outline_rounded,
          texto: context.textos.accesoIniciarSesion,
          conFlecha: true,
          alPulsar: alIniciar,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                context.textos.accesoOExplora,
                style: nota.copyWith(fontSize: 14),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 18),
        _Boton(
          color: ColoresMarca.marron,
          sobre: SurcaFijos.crema,
          icono: Icons.storefront_outlined,
          texto: context.textos.accesoExplorarProductos,
          alPulsar: alExplorar,
        ),
        const SizedBox(height: 22),
        // Con letra grande baja de línea en vez de salirse.
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(Icons.pedal_bike_rounded, size: 18, color: marron),
            const SizedBox(width: 6),
            Text(context.textos.accesoEresRepartidor, style: nota),
            TextButton(
              onPressed: alRepartidor,
              style: TextButton.styleFrom(
                foregroundColor: marron,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: Text(
                context.textos.accesoRegistrateAqui,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        EnlacesLegales(color: tinta),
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
                    Imagenes.piezaLogo(pieza),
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
    required this.sobre,
    required this.icono,
    required this.texto,
    required this.alPulsar,
    this.conFlecha = false,
  });

  final Color color;

  /// El color del texto y los íconos.
  final Color sobre;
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
          foregroundColor: sobre,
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
