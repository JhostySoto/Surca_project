import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../theme/app_theme.dart';
import 'estilo_acceso.dart';
import '../l10n/textos.dart';

/// Dos tarjetas para elegir cómo se va a usar Surca: como productor o como
/// comprador. Con [detalle] cada una lleva una frase que lo explica y van una
/// debajo de la otra; sin él van lado a lado y ocupan menos.
class SelectorRol extends StatelessWidget {
  const SelectorRol({
    super.key,
    required this.valor,
    required this.alCambiar,
    this.detalle = false,
    this.siempreClaro = false,
  });

  final Rol valor;
  final ValueChanged<Rol> alCambiar;
  final bool detalle;

  /// Colores fijos para las pantallas de entrada, que siempre son claras.
  final bool siempreClaro;

  @override
  Widget build(BuildContext context) {
    final frases = {
      Rol.productor: context.textos.accesoRolProductor,
      Rol.comprador: context.textos.accesoRolComprador,
    };
    final tarjetas = [
      for (final rol in frases.keys)
        _Tarjeta(
          rol: rol,
          elegido: rol == valor,
          detalle: detalle,
          siempreClaro: siempreClaro,
          frase: frases[rol]!,
          alTocar: () => alCambiar(rol),
        ),
    ];
    if (EstiloAcceso.enTarjeta(context)) {
      return _Pestanas(valor: valor, alCambiar: alCambiar);
    }
    if (detalle) {
      return Column(
        children: [tarjetas.first, const SizedBox(height: 10), tarjetas.last],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: tarjetas.first),
          const SizedBox(width: 10),
          Expanded(child: tarjetas.last),
        ],
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.rol,
    required this.elegido,
    required this.detalle,
    required this.siempreClaro,
    required this.frase,
    required this.alTocar,
  });

  final Rol rol;
  final bool elegido;
  final bool detalle;
  final bool siempreClaro;
  final String frase;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final verde = siempreClaro ? SurcaFijos.verdeOscuro : colores.primary;
    final fondoElegido = siempreClaro
        ? SurcaFijos.verdeSuave
        : colores.primaryContainer;
    final fondo = siempreClaro ? SurcaFijos.crema : colores.surface;
    final borde = siempreClaro ? bordeTarjetaClaro : colores.outlineVariant;
    final texto = siempreClaro ? SurcaFijos.marron : colores.secondary;
    final icono = Icon(
      rol == Rol.productor
          ? Icons.agriculture_outlined
          : Icons.shopping_basket_outlined,
      size: detalle ? 30 : 28,
      color: verde,
    );
    final titulo = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: detalle ? Alignment.centerLeft : Alignment.center,
      // Con letra grande se achica en vez de partir la palabra.
      child: Text(
        rol.etiqueta,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontSize: detalle ? 19 : 18,
          fontWeight: FontWeight.w800,
          color: verde,
        ),
      ),
    );
    final marca = Icon(
      elegido ? Icons.check_circle_rounded : Icons.circle_outlined,
      size: 24,
      color: elegido ? verde : borde,
    );
    final radio = BorderRadius.circular(18);
    return Semantics(
      button: true,
      selected: elegido,
      child: Material(
        color: elegido ? fondoElegido : fondo,
        shape: RoundedRectangleBorder(
          borderRadius: radio,
          side: BorderSide(color: elegido ? verde : borde, width: 2),
        ),
        child: InkWell(
          onTap: alTocar,
          customBorder: RoundedRectangleBorder(borderRadius: radio),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: detalle
                ? Row(
                    children: [
                      icono,
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            titulo,
                            const SizedBox(height: 2),
                            Text(
                              frase,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.25,
                                color: texto,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      marca,
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [icono, marca],
                      ),
                      const SizedBox(height: 8),
                      Align(alignment: Alignment.centerLeft, child: titulo),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Dos pestañas con una raya que se corre bajo la elegida.
class _Pestanas extends StatelessWidget {
  const _Pestanas({required this.valor, required this.alCambiar});

  final Rol valor;
  final ValueChanged<Rol> alCambiar;

  @override
  Widget build(BuildContext context) {
    Widget pestana(Rol rol) {
      final elegido = rol == valor;
      return Expanded(
        child: Semantics(
          button: true,
          selected: elegido,
          child: InkWell(
            onTap: () => alCambiar(rol),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  rol.etiqueta,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: elegido ? FontWeight.w700 : FontWeight.w500,
                    color: elegido
                        ? EstiloAcceso.de(context).verde
                        : EstiloAcceso.de(context).textoSuave,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SizedBox(
            height: 1,
            child: ColoredBox(color: EstiloAcceso.de(context).borde),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: Row(
            children: [pestana(Rol.productor), pestana(Rol.comprador)],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedAlign(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: valor == Rol.productor
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: .5,
              child: SizedBox(
                height: 2.5,
                child: ColoredBox(color: EstiloAcceso.de(context).verde),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Borde de las tarjetas en las pantallas siempre claras.
const bordeTarjetaClaro = Color(0xFFB9C7B5);
