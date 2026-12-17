import 'package:flutter/material.dart';

import '../l10n/traductor.dart';
import '../models/pedido.dart';

/// Cómo se separan los pedidos del comprador: los que siguen en camino y el
/// historial (entregados y rechazados), para no tenerlo todo en una lista.
enum GrupoPedidos {
  activos('Pedidos activos', 'Activos'),
  entregados('Entregados', 'Entregados'),
  rechazados('Rechazados', 'Rechazados');

  const GrupoPedidos(this._titulo, this._corto);

  final String _titulo;
  final String _corto;

  /// Nombre de la pestaña en computadora.
  String get titulo => _titulo.tr;

  /// Nombre corto para los botones del teléfono.
  String get corto => _corto.tr;

  /// Los entregados y rechazados se agrupan por mes, como un historial.
  bool get esHistorial => this != activos;

  bool tiene(Pedido p) => switch (p.estado) {
    EstadoPedido.enviado || EstadoPedido.confirmado => this == activos,
    EstadoPedido.entregado => this == entregados,
    EstadoPedido.rechazado => this == rechazados,
  };

  /// Pedidos de este grupo, del más nuevo al más viejo.
  List<Pedido> de(List<Pedido> pedidos) =>
      pedidos.where(tiene).toList()
        ..sort((a, b) => b.creadoEn.compareTo(a.creadoEn));

  /// Texto cuando el grupo está vacío.
  String get vacio => switch (this) {
    activos => 'No tienes pedidos en camino.'.tr,
    entregados => 'Todavía no te han entregado ningún pedido.'.tr,
    rechazados => 'No tienes pedidos rechazados.'.tr,
  };
}

/// "Diciembre 2026" o "December 2026", según el idioma.
String mesYAnio(DateTime fecha) {
  const meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final nombres = ControlIdioma.instancia.esIngles ? months : meses;
  return '${nombres[fecha.month - 1]} ${fecha.year}';
}

/// Separa pedidos ya ordenados en bloques por mes.
List<({String mes, List<Pedido> pedidos})> porMes(List<Pedido> pedidos) {
  final bloques = <({String mes, List<Pedido> pedidos})>[];
  for (final p in pedidos) {
    final mes = mesYAnio(p.creadoEn.toLocal());
    if (bloques.isEmpty || bloques.last.mes != mes) {
      bloques.add((mes: mes, pedidos: [p]));
    } else {
      bloques.last.pedidos.add(p);
    }
  }
  return bloques;
}

/// Título de un mes dentro del historial.
class TituloMes extends StatelessWidget {
  const TituloMes(this.mes, {super.key});

  final String mes;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10, left: 4),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 18, color: colores.secondary),
          const SizedBox(width: 6),
          Text(
            mes,
            style: Theme.of(context).textTheme.titleSmall!.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colores.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Divider(color: colores.outlineVariant)),
        ],
      ),
    );
  }
}

/// Botones para elegir el grupo en el teléfono, con cuántos tiene cada uno.
class FiltroPedidos extends StatelessWidget {
  const FiltroPedidos({
    super.key,
    required this.valor,
    required this.pedidos,
    required this.alCambiar,
  });

  final GrupoPedidos valor;
  final List<Pedido> pedidos;
  final ValueChanged<GrupoPedidos> alCambiar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          for (final g in GrupoPedidos.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: Key('filtro_${g.name}'),
                selected: g == valor,
                showCheckmark: false,
                avatar: Icon(
                  switch (g) {
                    GrupoPedidos.activos => Icons.local_shipping_outlined,
                    GrupoPedidos.entregados => Icons.task_alt_rounded,
                    GrupoPedidos.rechazados => Icons.block_rounded,
                  },
                  size: 18,
                  color: g == valor ? colores.onPrimary : colores.secondary,
                ),
                label: Text('${g.corto} (${g.de(pedidos).length})'),
                labelStyle: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: g == valor ? colores.onPrimary : colores.onSurface,
                ),
                selectedColor: colores.primary,
                backgroundColor: colores.surface,
                side: BorderSide(
                  color: g == valor ? colores.primary : colores.outlineVariant,
                ),
                shape: const StadiumBorder(),
                onSelected: (_) => alCambiar(g),
              ),
            ),
        ],
      ),
    );
  }
}
