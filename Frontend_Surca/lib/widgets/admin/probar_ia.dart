import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/prueba_ia_simulada.dart';
import '../../data/unidades.dart';
import '../../l10n/traductor.dart';
import '../../tema/tema_app.dart';
import 'datos_admin.dart' show fechaCorta;
import 'piezas_admin.dart';

/// Para ver al modelo en acción: se toca un producto, aparece lo que estima
/// para las próximas 2 semanas y se compara con lo que uno tiene. Datos
/// simulados.
class ProbarIa extends StatefulWidget {
  const ProbarIa({super.key});

  @override
  State<ProbarIa> createState() => _ProbarIaState();
}

class _ProbarIaState extends State<ProbarIa> {
  late var _producto = pruebaIa.firstWhere(
    (p) => p.producto == 'Tomate riñón',
    orElse: () => pruebaIa.first,
  );
  final _tengo = TextEditingController();
  String _unidad = 'libra';
  bool _comparar = false;

  @override
  void dispose() {
    _tengo.dispose();
    super.dispose();
  }

  /// Unas libras dichas en la unidad elegida.
  String _decir(num libras) {
    final valor = libras / librasPorUnidad[_unidad]!;
    final cifra = _unidad == 'quintal'
        ? valor.toStringAsFixed(1).replaceAll('.', ',').replaceAll(',0', '')
        : '${valor.round()}';
    return '$cifra ${nombreUnidad(_unidad, cifra == '1' ? 1 : 2)}';
  }

  double? get _cantidad =>
      double.tryParse(_tengo.text.trim().replaceAll(',', '.'));

  void _sumar(int paso) {
    final nueva = math.max(0, (_cantidad ?? 0) + paso);
    setState(() {
      _tengo.text = nueva == nueva.roundToDouble()
          ? '${nueva.round()}'
          : nueva.toStringAsFixed(1).replaceAll('.', ',');
    });
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final p = _producto;
    final total = p.futuras.fold(0, (suma, s) => suma + s.libras);

    final elegir = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _Paso(1, 'Toca un producto'.tr),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final x in pruebaIa)
              ChoiceChip(
                key: Key('probar_${x.producto}'),
                label: Text(x.producto),
                labelStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: x.producto == p.producto
                      ? colores.onPrimary
                      : colores.onSurface,
                ),
                selected: x.producto == p.producto,
                selectedColor: colores.primary,
                checkmarkColor: colores.onPrimary,
                onSelected: (_) => setState(() => _producto = x),
              ),
          ],
        ),
      ],
    );

    final tienes = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _Paso(2, '¿Cuánto tienes?'.tr),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'libra', label: Text('Libras'.tr)),
            ButtonSegment(value: 'kilo', label: Text('Kilos'.tr)),
            ButtonSegment(value: 'quintal', label: Text('Quintales'.tr)),
          ],
          selected: {_unidad},
          showSelectedIcon: false,
          // Letra que quepa en el teléfono sin partir "Quintales".
          style: const ButtonStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 4),
            ),
            textStyle: WidgetStatePropertyAll(
              TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          onSelectionChanged: (s) => setState(() {
            _unidad = s.first;
            // La cifra escrita era de otra unidad.
            _tengo.clear();
          }),
        ),
        Row(
          spacing: 8,
          children: [
            IconButton.filledTonal(
              tooltip: 'Quitar'.tr,
              onPressed: () => _sumar(_unidad == 'quintal' ? -1 : -10),
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: TextField(
                key: const Key('probar_tengo'),
                controller: _tengo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(
                  hintText: '0',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Agregar'.tr,
              onPressed: () => _sumar(_unidad == 'quintal' ? 1 : 10),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ],
    );

    final libras = _cantidad == null
        ? null
        : _cantidad! * librasPorUnidad[_unidad]!;
    final alcanza = libras != null && libras >= total - 0.5;
    final color = libras == null || alcanza
        ? colores.primary
        : ColoresMarca.terracota;

    // La respuesta, en grande: primero lo que se pedirá y luego si alcanza.
    final respuesta = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'En 2 semanas se pedirían cerca de'.tr,
            style: const TextStyle(fontSize: 15),
          ),
          Text(
            _decir(total),
            key: const Key('probar_total'),
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          Text(otrosPesos(total), style: letraTenue(context, 13)),
          const Divider(height: 20),
          Row(
            children: [
              Icon(
                libras == null
                    ? Icons.touch_app_outlined
                    : alcanza
                    ? Icons.check_circle_rounded
                    : Icons.warning_amber_rounded,
                color: color,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  libras == null
                      ? 'Escribe cuánto tienes y te digo si alcanza.'.tr
                      : alcanza
                      ? 'Sí te alcanza'.tr
                      : 'Te faltarían {0}'.trCon([_decir(total - libras)]),
                  style: TextStyle(
                    fontSize: libras == null ? 14 : 19,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final grafica = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        // Las barras nuevas crecen cada vez que se cambia de producto.
        TweenAnimationBuilder<double>(
          key: ValueKey(p.producto),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, avance, _) =>
              _Grafica(p.pasadas, p.futuras, avance, _comparar),
        ),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _Leyenda(ColoresMarca.verdeSuave, 'Lo que se pidió'.tr),
            if (_comparar)
              _Leyenda(colores.primary, 'Lo que habría estimado'.tr),
            _Leyenda(ColoresMarca.terracota, 'Estimación nueva'.tr),
          ],
        ),
        Text(
          'Las cifras de la gráfica están en libras.'.tr,
          style: letraTenue(context, 13),
        ),
        // Sin esto, el fondo de la tarjeta tapa el toque del interruptor.
        Material(
          type: MaterialType.transparency,
          child: SwitchListTile(
            key: const Key('probar_comparar'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Comprobar su acierto'.tr,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              _comparar
                  ? 'En semanas que no vio al aprender, se equivoca en promedio {0} libras por semana.'
                        .trCon([p.error])
                  : 'Compara lo que habría estimado con lo que se pidió.'.tr,
              style: letraTenue(context, 13),
            ),
            value: _comparar,
            onChanged: (v) => setState(() => _comparar = v),
          ),
        ),
        Text(
          'Para estimar mira las últimas 4 semanas, el mes, los feriados y qué producto es.'
              .tr,
          style: letraTenue(context, 13),
        ),
      ],
    );

    return TarjetaAdmin(
      relleno: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Probar la IA'.tr, style: letraTitulo(context, 20)),
              Text(
                'Todo sale de pedidos simulados: sirve para ver cómo trabaja.'
                    .tr,
                style: letraTenue(context, 14),
              ),
            ],
          ),
          elegir,
          LayoutBuilder(
            builder: (context, medida) => medida.maxWidth < 760
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [tienes, respuesta, grafica],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 20,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [tienes, respuesta],
                        ),
                      ),
                      Expanded(flex: 3, child: grafica),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// El número de cada paso, para saber por dónde empezar.
class _Paso extends StatelessWidget {
  const _Paso(this.numero, this.texto);

  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: colores.primary,
          child: Text(
            '$numero',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colores.onPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Leyenda extends StatelessWidget {
  const _Leyenda(this.color, this.texto);

  final Color color;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 12, color: color),
      const SizedBox(width: 6),
      Flexible(child: Text(texto, style: letraTenue(context, 13))),
    ],
  );
}

/// Barras por semana: las pasadas y, a la derecha, las dos estimadas.
class _Grafica extends StatelessWidget {
  const _Grafica(this.pasadas, this.futuras, this.avance, this.comparar);

  final List<({String semana, int libras, int? modelo})> pasadas;
  final List<({String semana, int libras})> futuras;

  /// De 0 a 1: cuánto han crecido las barras estimadas.
  final double avance;
  final bool comparar;

  static const _alto = 150.0;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, medida) {
        // En el teléfono caben menos semanas.
        final vistas = medida.maxWidth < 560
            ? pasadas.sublist(pasadas.length - 5)
            : pasadas;
        final mayor = [
          for (final s in vistas) math.max(s.libras, s.modelo ?? 0),
          for (final s in futuras) s.libras,
        ].fold(1, math.max);

        Widget barra(int libras, Color color, [double parte = 1]) => Container(
          height: _alto * libras / mayor * parte,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        );
        Widget semana(String fecha, String cifra, Widget barras) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  cifra,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                barras,
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    fechaCorta('${fecha}T12:00:00').substring(0, 5),
                    style: letraTenue(context, 12),
                  ),
                ),
              ],
            ),
          ),
        );

        return SizedBox(
          height: _alto + 56,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final s in vistas)
                semana(
                  s.semana,
                  '${s.libras}',
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: barra(s.libras, ColoresMarca.verdeSuave)),
                      if (comparar && s.modelo != null)
                        Expanded(child: barra(s.modelo!, colores.primary)),
                    ],
                  ),
                ),
              Container(
                width: 1.5,
                height: _alto,
                margin: const EdgeInsets.only(left: 4, right: 4, bottom: 20),
                color: colores.outlineVariant,
              ),
              for (final s in futuras)
                semana(
                  s.semana,
                  avance == 0 ? '?' : '${(s.libras * avance).round()}',
                  Row(
                    children: [
                      Expanded(
                        child: barra(s.libras, ColoresMarca.terracota, avance),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
