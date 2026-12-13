import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../theme/app_theme.dart';
import '../l10n/traductor.dart';
import 'estilo_acceso.dart';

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

  static Map<Rol, String> get _frases => {
    Rol.productor: 'Vendo lo que cultivo o produzco'.tr,
    Rol.comprador: 'Compro directo a productores de Loja'.tr,
  };

  @override
  Widget build(BuildContext context) {
    final tarjetas = [
      for (final rol in _frases.keys)
        _Tarjeta(
          rol: rol,
          elegido: rol == valor,
          detalle: detalle,
          siempreClaro: siempreClaro,
          frase: _frases[rol]!,
          alTocar: () => alCambiar(rol),
        ),
    ];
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
    final compacta = EstiloAcceso.enTarjeta(context);
    final radio = BorderRadius.circular(compacta ? 12 : 18);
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
            padding: compacta
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 7)
                : const EdgeInsets.all(14),
            child: compacta
                ? Row(
                    children: [
                      Icon(icono.icon, size: 20, color: verde),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              rol.etiqueta,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: verde,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Icon(marca.icon, size: 19, color: marca.color),
                    ],
                  )
                : detalle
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

/// Borde de las tarjetas en las pantallas siempre claras.
const bordeTarjetaClaro = Color(0xFFB9C7B5);
