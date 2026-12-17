import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';

/// Cifras calculadas en la app a partir de la lista de pedidos que ya
/// entrega la API (/admin/pedidos). No hace falta otra ruta en el servidor.
class Metricas {
  Metricas._({
    required this.porDia,
    required this.porEstado,
    required this.productos,
    required this.productores,
    required this.total,
    required this.ticketPromedioCentavos,
  });

  /// Días que muestra el gráfico de pedidos.
  static const dias = 14;

  /// Pedidos de cada uno de los últimos [dias] días, del más viejo a hoy.
  final List<({DateTime dia, int pedidos})> porDia;

  /// Cuántos pedidos hay en cada estado.
  final Map<String, int> porEstado;

  /// Productos con más pedidos (sin contar rechazados), de mayor a menor.
  final List<({String nombre, int pedidos})> productos;

  /// Lo entregado por cada productor, en centavos, de mayor a menor.
  final List<({String nombre, int centavos})> productores;

  final int total;

  /// Promedio de cada pedido entregado. Cero si todavía no hay entregas.
  final int ticketPromedioCentavos;

  int get entregados => porEstado['entregado'] ?? 0;
  int get rechazados => porEstado['rechazado'] ?? 0;

  /// Parte de los pedidos que llegó a entregarse (0 a 1).
  double get tasaEntrega => total == 0 ? 0 : entregados / total;
  double get tasaRechazo => total == 0 ? 0 : rechazados / total;

  static int _entero(Object? valor) =>
      valor is num ? valor.toInt() : num.tryParse('$valor')?.toInt() ?? 0;

  static List<({String nombre, int valor})> _ordenar(Map<String, int> m) {
    final filas = [for (final e in m.entries) (nombre: e.key, valor: e.value)];
    filas.sort((a, b) => b.valor.compareTo(a.valor));
    return filas.take(5).toList();
  }

  factory Metricas.desde(List<Fila> pedidos, {DateTime? hoy}) {
    final ahora = hoy ?? DateTime.now();
    final inicio = DateTime(
      ahora.year,
      ahora.month,
      ahora.day,
    ).subtract(const Duration(days: dias - 1));
    final conteoDia = List<int>.filled(dias, 0);
    final porEstado = <String, int>{
      'enviado': 0,
      'confirmado': 0,
      'rechazado': 0,
      'entregado': 0,
    };
    final productos = <String, int>{};
    final productores = <String, int>{};
    var sumaEntregado = 0;

    for (final p in pedidos) {
      final estado = '${p['estado']}';
      porEstado[estado] = (porEstado[estado] ?? 0) + 1;

      final fecha = DateTime.tryParse('${p['creado_en']}')?.toLocal();
      if (fecha != null) {
        final dia = DateTime(fecha.year, fecha.month, fecha.day);
        final i = dia.difference(inicio).inDays;
        if (i >= 0 && i < dias) conteoDia[i]++;
      }

      if (estado != 'rechazado') {
        final nombre = '${p['producto']}';
        productos[nombre] = (productos[nombre] ?? 0) + 1;
      }
      if (estado == 'entregado') {
        final centavos = _entero(p['total_centavos']);
        sumaEntregado += centavos;
        final quien = '${p['productor']}';
        productores[quien] = (productores[quien] ?? 0) + centavos;
      }
    }

    final entregados = porEstado['entregado']!;
    return Metricas._(
      porDia: [
        for (var i = 0; i < dias; i++)
          (
            dia: DateTime(inicio.year, inicio.month, inicio.day + i),
            pedidos: conteoDia[i],
          ),
      ],
      porEstado: porEstado,
      productos: [
        for (final f in _ordenar(productos))
          (nombre: f.nombre, pedidos: f.valor),
      ],
      productores: [
        for (final f in _ordenar(productores))
          (nombre: f.nombre, centavos: f.valor),
      ],
      total: pedidos.length,
      ticketPromedioCentavos: entregados == 0
          ? 0
          : (sumaEntregado / entregados).round(),
    );
  }
}

String _dolares(int centavos) =>
    '\$${(centavos / 100).toStringAsFixed(2).replaceAll('.', ',')}';

String _porciento(double parte) => '${(parte * 100).round()} %';

/// Bloque de métricas del resumen: indicadores, pedidos por día, estados,
/// productos más pedidos y ventas por productor.
class PanelMetricas extends StatelessWidget {
  const PanelMetricas({super.key, required this.metricas});

  final Metricas metricas;

  @override
  Widget build(BuildContext context) {
    final m = metricas;
    final colores = Theme.of(context).colorScheme;
    final coloresEstado = {
      'enviado': colores.secondary,
      'confirmado': colores.tertiary,
      'entregado': colores.primary,
      'rechazado': colores.error,
    };
    final nombresEstado = {
      'enviado': 'Enviados'.tr,
      'confirmado': 'Confirmados'.tr,
      'entregado': 'Entregados'.tr,
      'rechazado': 'Rechazados'.tr,
    };
    final ultimos7 = m.porDia
        .skip(Metricas.dias - 7)
        .fold<int>(0, (s, d) => s + d.pedidos);

    final tarjetas = [
      _Tarjeta(
        clave: 'metrica_por_dia',
        titulo: 'Pedidos por día'.tr,
        subtitulo: 'Últimos {0} días · {1} en la última semana'.trCon([
          Metricas.dias,
          ultimos7,
        ]),
        child: _Columnas(dias: m.porDia),
      ),
      _Tarjeta(
        clave: 'metrica_estados',
        titulo: 'Estado de los pedidos'.tr,
        subtitulo: '{0} pedidos en total'.trCon([m.total]),
        child: _BarraEstados(
          partes: [
            for (final e in nombresEstado.entries)
              (
                nombre: e.value,
                valor: m.porEstado[e.key] ?? 0,
                color: coloresEstado[e.key]!,
              ),
          ],
          total: m.total,
        ),
      ),
      _Tarjeta(
        clave: 'metrica_productos',
        titulo: 'Productos más pedidos'.tr,
        subtitulo: 'Número de pedidos, sin contar rechazados'.tr,
        child: _Barras(
          filas: [
            for (final p in m.productos)
              (nombre: p.nombre, valor: p.pedidos, texto: '${p.pedidos}'),
          ],
          color: colores.primary,
        ),
      ),
      _Tarjeta(
        clave: 'metrica_productores',
        titulo: 'Entregado por productor'.tr,
        subtitulo: 'Suma de pedidos entregados'.tr,
        child: _Barras(
          filas: [
            for (final p in m.productores)
              (
                nombre: p.nombre,
                valor: p.centavos,
                texto: _dolares(p.centavos),
              ),
          ],
          color: colores.secondary,
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _Indicador(
              icono: Icons.local_shipping_outlined,
              valor: _porciento(m.tasaEntrega),
              titulo: 'Tasa de entrega'.tr,
              color: colores.primary,
            ),
            _Indicador(
              icono: Icons.cancel_outlined,
              valor: _porciento(m.tasaRechazo),
              titulo: 'Tasa de rechazo'.tr,
              color: colores.error,
            ),
            _Indicador(
              icono: Icons.payments_outlined,
              valor: _dolares(m.ticketPromedioCentavos),
              titulo: 'Promedio por pedido entregado'.tr,
              color: colores.secondary,
            ),
          ],
        ),
        const SizedBox(height: 12),
        // En pantallas anchas las tarjetas van de dos en dos.
        LayoutBuilder(
          builder: (context, medidas) {
            final dos = medidas.maxWidth >= 700;
            final ancho = dos ? (medidas.maxWidth - 12) / 2 : medidas.maxWidth;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final t in tarjetas) SizedBox(width: ancho, child: t),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador({
    required this.icono,
    required this.valor,
    required this.titulo,
    required this.color,
  });

  final IconData icono;
  final String valor;
  final String titulo;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      width: 154,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color),
          const SizedBox(height: 6),
          Text(
            valor,
            style: tema.textTheme.headlineSmall!.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(titulo),
        ],
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.clave,
    required this.titulo,
    required this.subtitulo,
    required this.child,
  });

  final String clave;
  final String titulo;
  final String subtitulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      key: Key(clave),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tema.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            titulo,
            style: tema.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            subtitulo,
            style: tema.textTheme.bodySmall!.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

/// Gráfico de columnas: un día por columna, con el número encima.
class _Columnas extends StatelessWidget {
  const _Columnas({required this.dias});

  final List<({DateTime dia, int pedidos})> dias;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final maximo = dias.fold<int>(1, (m, d) => d.pedidos > m ? d.pedidos : m);
    const alto = 110.0;
    final chica = Theme.of(context).textTheme.labelSmall!
        .copyWith(color: colores.onSurfaceVariant);
    return Semantics(
      label: 'Pedidos por día'.tr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, d) in dias.indexed)
            Expanded(
              child: Tooltip(
                message: '${d.dia.day}/${d.dia.month}: ${d.pedidos}',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(d.pedidos == 0 ? '' : '${d.pedidos}', style: chica),
                    const SizedBox(height: 2),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: d.pedidos / maximo),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, _) => Container(
                        height: 4 + (alto - 4) * t,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: d.pedidos == 0
                              ? colores.outlineVariant
                              : colores.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Solo algunas fechas, para que no se amontonen.
                    Text(
                      i % 3 == 1 || i == dias.length - 1
                          ? '${d.dia.day}/${d.dia.month}'
                          : '',
                      style: chica,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Una barra partida por estado y, debajo, la leyenda con porcentajes.
class _BarraEstados extends StatelessWidget {
  const _BarraEstados({required this.partes, required this.total});

  final List<({String nombre, int valor, Color color})> partes;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 22,
            child: total == 0
                ? ColoredBox(color: colores.outlineVariant)
                : Row(
                    // Sin esto cada parte queda sin alto y no se ve.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final p in partes)
                        if (p.valor > 0)
                          Expanded(
                            flex: p.valor,
                            child: ColoredBox(color: p.color),
                          ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        for (final p in partes)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: p.color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(p.nombre)),
                Text(
                  '${p.valor} · ${_porciento(total == 0 ? 0 : p.valor / total)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Barras horizontales con el nombre arriba y la cifra a la derecha.
class _Barras extends StatelessWidget {
  const _Barras({required this.filas, required this.color});

  final List<({String nombre, int valor, String texto})> filas;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    if (filas.isEmpty) return Text('Todavía no hay datos.'.tr);
    final maximo = filas.first.valor == 0 ? 1 : filas.first.valor;
    return Column(
      children: [
        for (final f in filas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        f.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      f.texto,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: f.valor / maximo),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, _) => LinearProgressIndicator(
                      value: t,
                      minHeight: 10,
                      color: color,
                      backgroundColor: colores.outlineVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
