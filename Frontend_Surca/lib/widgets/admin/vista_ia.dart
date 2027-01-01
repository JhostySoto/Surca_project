import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/api_admin.dart';
import '../../data/consumo_loja_simulado.dart';
import '../../data/unidades.dart';
import '../../l10n/traductor.dart';
import '../../tema/tema_app.dart';
import 'datos_admin.dart' show dolares, fechaCorta;
import 'piezas_admin.dart';
import 'probar_ia.dart';

/// Error medio (MAE) sobre pedidos simulados, copiado de
/// AI_Surca/reports/resultados_simulado.md. Menos es mejor.
const _precision = [
  (semanas: 1, base: 10.6, modelo: 9.9),
  (semanas: 2, base: 10.8, modelo: 9.9),
];

/// Lo que hace la inteligencia artificial de Surca: la demanda que estima,
/// lo que puede faltar, qué tan acertada es y las fotos que marcó.
class VistaIa extends StatelessWidget {
  const VistaIa({
    super.key,
    required this.estimaciones,
    required this.fotosPorRevisar,
    required this.alVerFotos,
    this.masPedidos = const [],
    this.sinEstimacion = 0,
    this.cabeza,
  });

  /// Lo más pedido según los pedidos guardados (no lo calcula el modelo).
  final List<Fila> masPedidos;

  /// Productos publicados para los que todavía no hay estimación.
  final int sinEstimacion;

  /// Una fila por producto y semana.
  final List<Fila> estimaciones;
  final int fotosPorRevisar;
  final VoidCallback alVerFotos;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) {
    final porProducto = <Object?, List<Fila>>{};
    for (final e in estimaciones) {
      porProducto.putIfAbsent(e['producto_id'], () => []).add(e);
    }
    // Primero lo que más dinero movería: así se comparan libras con unidades.
    final demandados = porProducto.values.toList()
      ..sort((a, b) => _valor(b).compareTo(_valor(a)));
    // Cuánto se esperaría comprar cada semana, en centavos.
    final porSemana = <String, double>{};
    for (final e in estimaciones) {
      porSemana.update(
        '${e['semana_inicio']}',
        (v) => v + _centavos(e),
        ifAbsent: () => _centavos(e),
      );
    }
    final faltan = demandados.where((s) => !_alcanza(s)).toList();

    final cifras = <Widget>[
      _CompraEstimada(porSemana),
      const _Precision(),
      _Alertas(faltan),
    ];
    final izquierda = <Widget>[
      _Panel(
        titulo: 'Alerta de demanda crítica (próximas 2 semanas)'.tr,
        child: porProducto.isEmpty
            ? const _SinDatos()
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (faltan.isEmpty)
                    Text('Con lo que hay alcanza para las dos semanas.'.tr),
                  for (final semanas in faltan) _Critico(semanas),
                  if (sinEstimacion > 0)
                    Text(
                      'Productos todavía sin estimación: {0}.'.trCon([
                        sinEstimacion,
                      ]),
                      style: letraTenue(context, 13),
                    ),
                ],
              ),
      ),
      _Panel(
        titulo: 'Proyección de demanda en Loja (8 productos)'.tr,
        detalle: 'Estimado para 2 semanas con pedidos simulados'.tr,
        child: const _Proyeccion(),
      ),
    ];
    final derecha = <Widget>[
      _Panel(
        titulo: 'Lo más pedido hasta hoy'.tr,
        child: _Historial(masPedidos),
      ),
      _Panel(
        titulo: 'Calidad del catálogo y fotos'.tr,
        child: _Fotos(fotosPorRevisar, alVerFotos),
      ),
      _Panel(
        titulo: 'Distribución de la demanda estimada'.tr,
        detalle: 'Libras en Loja, simuladas'.tr,
        child: const _Reparto(),
      ),
    ];

    // Pegado a la esquina y usando todo el ancho, sin márgenes grandes.
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ?cabeza,
        LayoutBuilder(
          builder: (context, medida) {
            final ancho = medida.maxWidth >= 820;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                _Encabezado(alExportar: () => _copiar(context, demandados)),
                if (ancho)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [for (final x in cifras) Expanded(child: x)],
                    ),
                  )
                else
                  ...cifras,
                const ProbarIa(),
                if (ancho)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: izquierda,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: derecha,
                        ),
                      ),
                    ],
                  )
                else ...[
                  ...izquierda,
                  ...derecha,
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  /// Copia el reporte como texto separado por tabulaciones, que se pega tal
  /// cual en una hoja de cálculo.
  Future<void> _copiar(
    BuildContext context,
    List<List<Fila>> demandados,
  ) async {
    final lineas = [
      'IA Surca: datos simulados, no son pedidos reales',
      '',
      'Producto\tProductor\tTiene\tLe podrían pedir (2 semanas)',
      for (final s in demandados)
        '${s.first['producto']}\t${s.first['productor']}\t'
            '${s.first['disponible']}\t${_total(s).round()}',
      '',
      'Consumo estimado en Loja\tLibras (2 semanas)',
      for (final p in consumoLoja) '${p.producto}\t${p.libras}',
    ];
    final aviso = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: lineas.join('\n')));
    aviso.showSnackBar(
      SnackBar(
        content: Text('Reporte copiado. Pégalo en una hoja de cálculo.'.tr),
      ),
    );
  }
}

double _centavos(Fila e) =>
    (e['cantidad'] as num) * ((e['precio_centavos'] as num?) ?? 0).toDouble();

double _valor(List<Fila> semanas) =>
    semanas.fold(0, (suma, s) => suma + _centavos(s));

double _total(List<Fila> semanas) =>
    semanas.fold(0, (suma, s) => suma + (s['cantidad'] as num));

bool _alcanza(List<Fila> semanas) =>
    (semanas.first['disponible'] as num) >= _total(semanas);

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.alExportar});

  final VoidCallback alExportar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 6,
              children: [
                Text(
                  'IA Surca · Predicción y demanda'.tr,
                  style: letraTitulo(context, 22),
                ),
                _Etiqueta(
                  Icons.info_outline_rounded,
                  'Datos simulados'.tr,
                  colores.secondary,
                ),
              ],
            ),
            Text(
              'Estimaciones de consumo, inventario y venta para Loja'.tr,
              style: letraTenue(context, 14),
            ),
          ],
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 6,
          children: [
            _Etiqueta(
              Icons.calendar_today_outlined,
              'Próximas 2 semanas'.tr,
              colores.primary,
            ),
            OutlinedButton.icon(
              key: const Key('ia_copiar'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: alExportar,
              icon: const Icon(Icons.copy_rounded, size: 17),
              label: Text('Copiar reporte'.tr),
            ),
          ],
        ),
      ],
    );
  }
}

/// Una pastilla pequeña con ícono y palabra.
class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.icono, this.texto, this.color);

  final IconData icono;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 15, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.titulo, required this.child, this.detalle});

  final String titulo;
  final String? detalle;
  final Widget child;

  @override
  Widget build(BuildContext context) => TarjetaAdmin(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(titulo, style: letraTitulo(context, 17)),
        if (detalle case final d?) Text(d, style: letraTenue(context, 13)),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

/// Una de las tres cifras de arriba.
class _Cifra extends StatelessWidget {
  const _Cifra({
    required this.titulo,
    required this.valor,
    required this.detalle,
    this.llave,
    this.etiqueta,
    this.adorno,
  });

  final String titulo;
  final String valor;
  final String detalle;
  final Key? llave;
  final Widget? etiqueta;
  final Widget? adorno;

  @override
  Widget build(BuildContext context) => TarjetaAdmin(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                titulo,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ?etiqueta,
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                valor,
                key: llave,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            ?adorno,
          ],
        ),
        Text(detalle, style: letraTenue(context, 12.5)),
      ],
    ),
  );
}

class _CompraEstimada extends StatelessWidget {
  const _CompraEstimada(this.porSemana);

  /// Semana ('2027-01-03') y centavos.
  final Map<String, double> porSemana;

  @override
  Widget build(BuildContext context) {
    final semanas = porSemana.keys.toList()..sort();
    final total = porSemana.values.fold<double>(0, (a, b) => a + b);
    final mayor = porSemana.values.fold<double>(0, math.max);
    return _Cifra(
      titulo: 'Estimación de compras'.tr,
      valor: dolares(total.round()),
      llave: const Key('ia_compras'),
      // Una barrita por semana, a la misma escala.
      adorno: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          for (final s in semanas)
            Container(
              width: 12,
              height: mayor <= 0 ? 0 : 30 * porSemana[s]! / mayor,
              color: ColoresMarca.verdeSuave,
            ),
        ],
      ),
      detalle: semanas.isEmpty
          ? 'Todavía no hay estimaciones'.tr
          : [
              for (final s in semanas)
                '${fechaCorta('${s}T12:00:00').substring(0, 5)}: '
                    '${dolares(porSemana[s]!.round())}',
            ].join('  ·  '),
    );
  }
}

class _Precision extends StatelessWidget {
  const _Precision();

  @override
  Widget build(BuildContext context) {
    // El promedio de cuánto menos se equivoca frente a un promedio simple.
    final menos =
        (_precision.fold<double>(
                  0,
                  (suma, p) => suma + (p.base - p.modelo) / p.base,
                ) /
                _precision.length *
                100)
            .round();
    return _Cifra(
      titulo: 'Precisión del modelo'.tr,
      valor: '$menos %',
      etiqueta: _Etiqueta(
        Icons.trending_up_rounded,
        'Mejora'.tr,
        Theme.of(context).colorScheme.primary,
      ),
      detalle: 'Menos error que un promedio simple (con pedidos simulados)'.tr,
    );
  }
}

class _Alertas extends StatelessWidget {
  const _Alertas(this.faltan);

  final List<List<Fila>> faltan;

  @override
  Widget build(BuildContext context) {
    final rojo = Theme.of(context).colorScheme.error;
    final n = faltan.length;
    return _Cifra(
      titulo: 'Alertas de stock crítico'.tr,
      valor: n == 1 ? '1 alerta activa'.tr : '{0} alertas activas'.trCon([n]),
      etiqueta: n == 0
          ? null
          : _Etiqueta(Icons.warning_amber_rounded, 'Atención'.tr, rojo),
      detalle: n == 0
          ? 'Ningún producto en riesgo'.tr
          : faltan.map((s) => s.first['producto']).join(', '),
    );
  }
}

/// Un producto que no alcanza: el stock frente a la demanda, y el aviso.
class _Critico extends StatelessWidget {
  const _Critico(this.semanas);

  final List<Fila> semanas;

  @override
  Widget build(BuildContext context) {
    final p = semanas.first;
    final total = _total(semanas).round();
    final hay = (p['disponible'] as num).round();
    final falta = total - hay;
    final colores = Theme.of(context).colorScheme;

    final barra = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${p['producto']}',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        Text('${p['productor']}', style: letraTenue(context, 13)),
        const SizedBox(height: 12),
        Text(
          'Stock actual: {0} {1}'.trCon([hay, nombreUnidad(p['unidad'], hay)]),
          style: const TextStyle(fontSize: 13),
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: total <= 0 ? 1 : hay / total,
          minHeight: 9,
          borderRadius: BorderRadius.circular(5),
        ),
        const SizedBox(height: 4),
        Text(
          'Demanda estimada: {0} {1}'.trCon([
            total,
            nombreUnidad(p['unidad'], total),
          ]),
          textAlign: TextAlign.end,
          style: const TextStyle(fontSize: 13),
        ),
      ],
    );
    final aviso = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colores.error.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colores.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: colores.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Falta estimada: {0} {1}'.trCon([
                    falta,
                    nombreUnidad(p['unidad'], falta),
                  ]),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colores.error,
                  ),
                ),
                Text(
                  'Riesgo de quedarse sin producto. Conviene avisar al productor.'
                      .tr,
                  style: TextStyle(fontSize: 13, color: colores.error),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, medida) => medida.maxWidth < 520
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [barra, aviso],
              )
            : Row(
                spacing: 18,
                children: [
                  Expanded(flex: 3, child: barra),
                  Expanded(flex: 2, child: aviso),
                ],
              ),
      ),
    );
  }
}

/// Los ocho productos que más se esperan consumir.
class _Proyeccion extends StatelessWidget {
  const _Proyeccion();

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final lista = consumoLoja.take(8).toList();
    final mayor = lista.first.libras;
    return LayoutBuilder(
      builder: (context, medida) {
        final angosto = medida.maxWidth < 480;
        return Column(
          children: [
            for (final (i, p) in lista.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        '${i + 1}. ${p.producto}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!angosto)
                      Expanded(
                        flex: 7,
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: p.libras / mayor,
                                  child: Container(
                                    height: 9,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      gradient: const LinearGradient(
                                        colors: [
                                          ColoresMarca.verdeOscuro,
                                          ColoresMarca.verdeSuave,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 112,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.libras} ${'libras'.tr}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            otrosPesos(p.libras),
                            style: letraTenue(context, 12),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 92,
                      child: Align(
                        alignment: Alignment.centerRight,
                        // Flecha y palabra: no depende solo del color.
                        child: switch (p.rumbo) {
                          1 => _Etiqueta(
                            Icons.trending_up_rounded,
                            'En alza'.tr,
                            colores.primary,
                          ),
                          -1 => _Etiqueta(
                            Icons.trending_down_rounded,
                            'En baja'.tr,
                            colores.error,
                          ),
                          _ => _Etiqueta(
                            Icons.trending_flat_rounded,
                            'Estable'.tr,
                            colores.onSurfaceVariant,
                          ),
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Lo más pedido según los pedidos guardados, como una tabla pequeña.
class _Historial extends StatelessWidget {
  const _Historial(this.filas);

  final List<Fila> filas;

  @override
  Widget build(BuildContext context) {
    if (filas.isEmpty) {
      return Text('Todavía no hay pedidos'.tr, style: letraTenue(context, 14));
    }
    final colores = Theme.of(context).colorScheme;
    Widget fila(
      String numero,
      String nombre,
      String cantidad, {
      bool titulo = false,
    }) {
      final letra = titulo
          ? letraTenue(context, 12.5)
          : const TextStyle(fontSize: 14);
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        color: titulo ? colores.surfaceContainer : null,
        child: Row(
          children: [
            SizedBox(width: 24, child: Text(numero, style: letra)),
            Expanded(child: Text(nombre, style: letra)),
            Text(
              cantidad,
              style: titulo
                  ? letra
                  : letra.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        fila('', 'Producto'.tr, 'Cantidad'.tr, titulo: true),
        for (final (i, f) in filas.indexed) ...[
          if (i > 0) Divider(height: 1, color: colores.outlineVariant),
          fila(
            '${i + 1}',
            '${f['producto']}',
            '${f['cantidad']} ${nombreUnidad(f['unidad'], f['cantidad'] as num)}',
          ),
        ],
      ],
    );
  }
}

const _tonos = [
  ColoresMarca.verdeOscuro,
  Color(0xFF5C8A5F),
  ColoresMarca.verdeSuave,
  Color(0xFFC4D6B8),
  Color(0xFFD5D5D0),
];

/// Qué parte de las libras estimadas es de cada tipo de producto.
class _Reparto extends StatelessWidget {
  const _Reparto();

  @override
  Widget build(BuildContext context) {
    final porTipo = <String, int>{};
    for (final p in consumoLoja) {
      porTipo.update(
        p.categoria,
        (v) => v + p.libras,
        ifAbsent: () => p.libras,
      );
    }
    final total = porTipo.values.fold(0, (a, b) => a + b);
    final tipos = porTipo.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Row(
      children: [
        CustomPaint(
          size: const Size.square(84),
          painter: _Anillo([for (final t in tipos) t.value / total]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            children: [
              for (final (i, t) in tipos.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: _tonos[i % _tonos.length],
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          t.key.tr,
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                      Text(
                        '${(t.value * 100 / total).round()} %',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Anillo extends CustomPainter {
  const _Anillo(this.partes);

  final List<double> partes;

  @override
  void paint(Canvas canvas, Size size) {
    final area = (Offset.zero & size).deflate(9);
    var desde = -math.pi / 2;
    for (final (i, parte) in partes.indexed) {
      canvas.drawArc(
        area,
        desde,
        parte * 2 * math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..color = _tonos[i % _tonos.length],
      );
      desde += parte * 2 * math.pi;
    }
  }

  @override
  bool shouldRepaint(_Anillo anterior) => false;
}

class _SinDatos extends StatelessWidget {
  const _SinDatos();

  @override
  Widget build(BuildContext context) => Text(
    'Todavía no hay estimaciones para las próximas semanas.'.tr,
    style: letraTenue(context, 14),
  );
}

class _Fotos extends StatelessWidget {
  const _Fotos(this.porRevisar, this.alVer);

  final int porRevisar;
  final VoidCallback alVer;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final color = porRevisar == 0 ? colores.primary : colores.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(
                porRevisar == 0
                    ? Icons.check_circle_outline_rounded
                    : Icons.flag_outlined,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  porRevisar == 0
                      ? 'Todo en orden: no hay fotos marcadas.'.tr
                      : 'Fotos marcadas por revisar: {0}'.trCon([porRevisar]),
                  style: TextStyle(fontSize: 13.5, color: color),
                ),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          key: const Key('ia_ver_fotos'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 38),
            textStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: alVer,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded, size: 17),
          label: Text('Ver fotos del catálogo'.tr),
        ),
      ],
    );
  }
}
