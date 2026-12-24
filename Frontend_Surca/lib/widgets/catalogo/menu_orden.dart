import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/calificaciones.dart';
import '../../l10n/traductor.dart';
import '../../models/filtro_catalogo.dart';
import '../../tema/tema_app.dart';

/// Selector del orden con aire de letrero de mercado: sin caja, la opción
/// elegida va en letra con serifa sobre un surco dorado, y al tocarla baja la
/// lista.
class MenuOrden extends StatelessWidget {
  const MenuOrden({super.key, required this.filtro, this.compacto = false});

  final FiltroCatalogo filtro;

  /// En el teléfono va más chico.
  final bool compacto;

  static String _nombre(OrdenCatalogo orden) => switch (orden) {
    OrdenCatalogo.recomendados => 'Recomendados'.tr,
    OrdenCatalogo.calificacion => 'Calificación'.tr,
    OrdenCatalogo.menorPrecio => 'Menor precio'.tr,
    OrdenCatalogo.mayorPrecio => 'Mayor precio'.tr,
  };

  /// Lo que va a la derecha de cada opción, para entenderla de un vistazo.
  static String _pista(OrdenCatalogo orden) => switch (orden) {
    OrdenCatalogo.recomendados => '',
    OrdenCatalogo.calificacion => '★★★★★',
    OrdenCatalogo.menorPrecio => r'$ → $$$',
    OrdenCatalogo.mayorPrecio => r'$$$ → $',
  };

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final claro = colores.brightness == Brightness.light;
    final fondo = claro ? ColoresMarca.crema : colores.surfaceContainerLow;
    return Semantics(
      label: 'Ordenar por'.tr,
      child: PopupMenuButton<OrdenCatalogo>(
        key: const Key('menu_orden'),
        // Sin globo de ayuda: tapaba la lista y el texto ya lo explica.
        tooltip: '',
        initialValue: filtro.orden,
        onSelected: filtro.elegirOrden,
        position: PopupMenuPosition.under,
        offset: const Offset(0, 8),
        padding: EdgeInsets.zero,
        // Para que el resalte al pasar el cursor no sea un cuadro gris.
        borderRadius: BorderRadius.circular(18),
        menuPadding: const EdgeInsets.symmetric(vertical: 6),
        clipBehavior: Clip.antiAlias,
        constraints: const BoxConstraints.tightFor(width: 250),
        color: fondo,
        elevation: 10,
        shadowColor: ColoresMarca.sombraSuave,
        shape: const RoundedRectangleBorder(
          // Dos esquinas muy redondas y dos casi rectas, como una hoja.
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(22),
            bottomRight: Radius.circular(22),
            topRight: Radius.circular(4),
            bottomLeft: Radius.circular(4),
          ),
        ),
        itemBuilder: (context) => [
          for (final orden in OrdenCatalogo.values)
            PopupMenuItem<OrdenCatalogo>(
              value: orden,
              padding: EdgeInsets.zero,
              height: 46,
              child: _Renglon(
                nombre: _nombre(orden),
                pista: _pista(orden),
                elegido: orden == filtro.orden,
                primero: orden == OrdenCatalogo.values.first,
                // Sin opiniones este orden no cambia nada: se avisa.
                aviso:
                    orden == OrdenCatalogo.calificacion &&
                        !Calificaciones.instancia.hayAlguna
                    ? 'Aún nadie ha calificado'.tr
                    : null,
              ),
            ),
        ],
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compacto ? 6 : 12,
            vertical: compacto ? 2 : 6,
          ),
          // Con la letra muy grande se achica para no salirse.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CustomPaint(
                  painter: const _Surco(),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      _nombre(filtro.orden),
                      style: TextStyle(
                        fontFamily: 'NotoSerif',
                        fontSize: compacto ? 13 : 17,
                        fontWeight: FontWeight.w700,
                        color: colores.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: compacto ? 17 : 22,
                  color: colores.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Una opción de la lista. La elegida lleva un brote y el fondo verde suave.
class _Renglon extends StatelessWidget {
  const _Renglon({
    required this.nombre,
    required this.pista,
    required this.elegido,
    required this.primero,
    this.aviso,
  });

  final String nombre;
  final String pista;
  final bool elegido;
  final bool primero;
  final String? aviso;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return CustomPaint(
      // Los renglones se separan con una línea cortada, como en una lista de
      // precios.
      foregroundPainter: primero ? null : const _Cortes(),
      child: Container(
        color: elegido ? ColoresMarca.verdeSuave.withValues(alpha: 0.28) : null,
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.fromLTRB(12, 6, 16, 6),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: elegido
                  ? Icon(Icons.eco_rounded, size: 17, color: colores.primary)
                  : null,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    nombre,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: elegido ? FontWeight.w700 : FontWeight.w500,
                      color: colores.onSurface,
                    ),
                  ),
                  if (aviso case final aviso?)
                    Text(
                      aviso,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10.5,
                        color: colores.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              pista,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: colores.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La línea ondulada bajo la opción elegida.
class _Surco extends CustomPainter {
  const _Surco();

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Path()..moveTo(0, size.height - 2);
    for (var x = 2.0; x <= size.width; x += 2) {
      linea.lineTo(x, size.height - 2 + math.sin(x / 5) * 1.6);
    }
    canvas.drawPath(
      linea,
      Paint()
        ..color = ColoresMarca.dorado
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Surco anterior) => false;
}

/// Línea de guiones en el borde de arriba de un renglón.
class _Cortes extends CustomPainter {
  const _Cortes();

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = ColoresMarca.dorado.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    for (var x = 16.0; x < size.width - 16; x += 7) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), pincel);
    }
  }

  @override
  bool shouldRepaint(_Cortes anterior) => false;
}
