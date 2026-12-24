import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';
import 'datos_admin.dart';
import 'piezas_admin.dart';
import 'vistas_admin.dart';

/// Cifras calculadas en la app a partir de la lista de pedidos que ya
/// entrega la API (/admin/pedidos). No hace falta otra ruta en el servidor.
class Metricas {
  Metricas._({
    required this.porDia,
    required this.porEstado,
    required this.productos,
    required this.productores,
    required this.total,
    required this.entregadoCentavos,
    required this.ticketPromedioCentavos,
  });

  /// Días que muestra el gráfico si no se elige otro período.
  static const dias = 14;

  /// Pedidos de cada día del período, del más viejo a hoy.
  final List<({DateTime dia, int pedidos})> porDia;

  /// Cuántos pedidos hay en cada estado.
  final Map<String, int> porEstado;

  /// Productos con más pedidos (sin contar rechazados), de mayor a menor.
  final List<({String nombre, int pedidos})> productos;

  /// Lo entregado por cada productor, en centavos, de mayor a menor.
  final List<({String nombre, int centavos})> productores;

  final int total;

  /// Suma de lo entregado, en centavos.
  final int entregadoCentavos;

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

  factory Metricas.desde(
    List<Fila> pedidos, {
    DateTime? hoy,
    int dias = Metricas.dias,
  }) {
    final ahora = hoy ?? DateTime.now();
    final inicio = DateTime(ahora.year, ahora.month, ahora.day - dias + 1);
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
      entregadoCentavos: sumaEntregado,
      ticketPromedioCentavos: entregados == 0
          ? 0
          : (sumaEntregado / entregados).round(),
    );
  }
}

String _porciento(double parte) => '${(parte * 100).round()} %';

/// El Resumen: cifras del período, gráficos y lo que falta por atender.
class VistaResumen extends StatelessWidget {
  const VistaResumen({
    super.key,
    required this.datos,
    required this.dias,
    required this.alVerPendientes,
    this.cabeza,
  });

  final DatosAdmin datos;

  /// Período elegido. Las cuentas y productos no dependen de él.
  final int dias;
  final VoidCallback alVerPendientes;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) {
    final m = Metricas.desde([
      for (final p in datos.pedidos)
        if (enLosUltimos(dias, p['creado_en'])) p,
    ], dias: dias);
    return LayoutBuilder(
      builder: (context, medidas) {
        final ancho = medidas.maxWidth;
        final cifras = _cifras(context, m);
        final graficos = [_porDia(context, m), _estados(context, m)];
        final detalles = [
          _productos(context, m),
          _productores(context, m),
          _pendientes(context),
        ];
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            ?cabeza,
            if (ancho >= 1000)
              FilaPareja(columnas: 4, hijos: cifras)
            else if (ancho >= 560)
              ...FilaPareja.repartir(2, cifras)
            else ...[
              // Teléfono: las dos cifras cortas van juntas.
              FilaPareja(columnas: 2, hijos: cifras.sublist(0, 2)),
              ...FilaPareja.repartir(1, cifras.sublist(2)),
            ],
            ...FilaPareja.repartir(ancho >= 760 ? 2 : 1, graficos),
            ...FilaPareja.repartir(ancho >= 1000 ? 3 : 1, detalles),
          ],
        );
      },
    );
  }

  List<Widget> _cifras(BuildContext context, Metricas m) {
    final r = datos.resumen;
    final estados = EstadoPedido.todos(context);
    Widget grande(String texto) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 28,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
    Widget conteo(Object? cuantos, String nombre) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          grande('$cuantos'),
          Text(nombre, style: letraTenue(context)),
        ],
      ),
    );
    Widget tasa(double parte, String nombre, EstadoPedido e) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _porciento(parte),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: e.texto,
            ),
          ),
          Text(nombre, style: letraTenue(context)),
          const SizedBox(height: 8),
          _BarraFina(parte: parte, color: e.barra),
        ],
      ),
    );
    return [
      _Cifra(
        icono: Icons.payments_outlined,
        titulo: 'Total entregado'.tr,
        children: [
          grande(dolares(m.entregadoCentavos)),
          Text(
            '{0} pedidos entregados'.trCon([m.entregados]),
            style: letraTenue(context),
          ),
          Text(
            'Promedio: {0}'.trCon([dolares(m.ticketPromedioCentavos)]),
            style: letraTenue(context),
          ),
        ],
      ),
      _Cifra(
        icono: Icons.receipt_long_outlined,
        titulo: 'Pedidos'.tr,
        children: [
          grande('${m.total}'),
          Text(
            '{0} por atender'.trCon([m.porEstado['enviado']]),
            style: letraTenue(context).copyWith(
              color: estados['enviado']!.texto,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '{0} confirmados'.trCon([m.porEstado['confirmado']]),
            style: letraTenue(context),
          ),
        ],
      ),
      _Cifra(
        icono: Icons.people_outline_rounded,
        titulo: 'Comunidad y catálogo'.tr,
        children: [
          Row(
            children: [
              conteo(r['productores'], 'Productores'.tr),
              conteo(r['compradores'], 'Compradores'.tr),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Repartidores activos: {0} de {1}'.trCon([
              r['repartidores_activos'] ?? 0,
              r['repartidores'] ?? 0,
            ]),
            key: const Key('repartidores_activos'),
            style: letraTenue(context).copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Productos: {0} publicados · {1} ocultos'.trCon([
              r['productos_publicados'],
              r['productos_ocultos'],
            ]),
            style: letraTenue(context),
          ),
        ],
      ),
      _Cifra(
        icono: Icons.local_shipping_outlined,
        titulo: 'Rendimiento'.tr,
        children: [
          Row(
            children: [
              tasa(m.tasaEntrega, 'Tasa de entrega'.tr, estados['entregado']!),
              const SizedBox(width: 16),
              tasa(m.tasaRechazo, 'Tasa de rechazo'.tr, estados['rechazado']!),
            ],
          ),
        ],
      ),
    ];
  }

  Widget _porDia(BuildContext context, Metricas m) {
    final ultimos7 = m.porDia
        .skip(m.porDia.length - 7)
        .fold<int>(0, (s, d) => s + d.pedidos);
    final mejor = m.porDia.reduce((a, b) => b.pedidos > a.pedidos ? b : a);
    return _Tarjeta(
      clave: 'metrica_por_dia',
      titulo: 'Pedidos por día'.tr,
      subtitulo: 'Últimos {0} días · {1} en la última semana'.trCon([
        dias,
        ultimos7,
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Columnas(dias: m.porDia),
          if (mejor.pedidos > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Día con más pedidos: {0} ({1})'.trCon([
                '${mejor.dia.day}/${mejor.dia.month}',
                mejor.pedidos,
              ]),
              style: letraTenue(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _estados(BuildContext context, Metricas m) => _Tarjeta(
    clave: 'metrica_estados',
    titulo: 'Estado de los pedidos'.tr,
    subtitulo: '{0} pedidos en total'.trCon([m.total]),
    child: _BarraEstados(
      partes: [
        for (final e in EstadoPedido.todos(context).entries)
          (estado: e.value, valor: m.porEstado[e.key] ?? 0),
      ],
      total: m.total,
    ),
  );

  Widget _productos(BuildContext context, Metricas m) => _Tarjeta(
    clave: 'metrica_productos',
    titulo: 'Productos más pedidos'.tr,
    subtitulo: 'Número de pedidos, sin contar rechazados'.tr,
    child: _Barras(
      filas: [
        for (final p in m.productos)
          (nombre: p.nombre, valor: p.pedidos, texto: '${p.pedidos}'),
      ],
      color: Theme.of(context).colorScheme.primary,
    ),
  );

  Widget _productores(BuildContext context, Metricas m) => _Tarjeta(
    clave: 'metrica_productores',
    titulo: 'Entregado por productor'.tr,
    // La app no cobra: es la suma de los pedidos entregados.
    subtitulo: 'Suma de pedidos entregados. La app no cobra.'.tr,
    child: _Barras(
      filas: [
        for (final p in m.productores)
          (nombre: p.nombre, valor: p.centavos, texto: dolares(p.centavos)),
      ],
      color: EstadoPedido.todos(context)['enviado']!.barra,
    ),
  );

  /// Lo que espera respuesta y lo último que hizo la administración.
  Widget _pendientes(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final pendientes = datos.pedidos.where((p) => p['estado'] == 'enviado');
    final ultima = datos.acciones.firstOrNull;
    return _Tarjeta(
      clave: 'pedidos_por_atender',
      titulo: 'Pedidos por atender'.tr,
      subtitulo: '{0} pendientes'.trCon([pendientes.length]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pendientes.isEmpty) Text('Todo está al día.'.tr),
          for (final p in pendientes.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${p['producto']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${dolares(p['total_centavos'])} · '
                          '${fechaCorta(p['creado_en'])}',
                          style: letraTenue(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PastillaEstado(p['estado']),
                ],
              ),
            ),
          if (pendientes.isNotEmpty)
            BotonBorde(
              texto: 'Ver pendientes'.tr,
              icono: Icons.arrow_forward_rounded,
              alPulsar: alVerPendientes,
            ),
          Divider(height: 28, color: colores.outlineVariant),
          Text(
            'Última acción'.tr,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          Text(
            ultima == null
                ? 'Todavía no hay acciones'.tr
                : '${nombreAccion(ultima['accion'])}: ${ultima['objetivo']} · '
                      '${fechaConHora(ultima['creado_en'])}',
            style: letraTenue(context),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de arriba: ícono, título y su cifra.
class _Cifra extends StatelessWidget {
  const _Cifra({
    required this.icono,
    required this.titulo,
    required this.children,
  });

  final IconData icono;
  final String titulo;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return TarjetaAdmin(
      relleno: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colores.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icono, size: 18, color: colores.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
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
  Widget build(BuildContext context) => TarjetaAdmin(
    key: Key(clave),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        Text(subtitulo, style: letraTenue(context)),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

/// Barra delgada que se llena hasta [parte] (0 a 1).
class _BarraFina extends StatelessWidget {
  const _BarraFina({required this.parte, required this.color});

  final double parte;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: parte),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => LinearProgressIndicator(
        value: t,
        minHeight: 6,
        color: color,
        backgroundColor: Theme.of(context).colorScheme.outlineVariant
            .withValues(alpha: 0.5),
      ),
    ),
  );
}

/// Gráfico de columnas: un día por columna, con el número encima.
class _Columnas extends StatelessWidget {
  const _Columnas({required this.dias});

  final List<({DateTime dia, int pedidos})> dias;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final maximo = dias.fold<int>(1, (m, d) => d.pedidos > m ? d.pedidos : m);
    const alto = 120.0;
    // Con muchos días no entran los números ni tantas fechas.
    final muchos = dias.length > 14;
    final cada = muchos ? 7 : 3;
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
                    Text(
                      d.pedidos == 0 || muchos ? '' : '${d.pedidos}',
                      style: chica,
                    ),
                    const SizedBox(height: 2),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: d.pedidos / maximo),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, _) => Container(
                        height: 4 + (alto - 4) * t,
                        margin: EdgeInsets.symmetric(
                          horizontal: muchos ? 1 : 2,
                        ),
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
                      (dias.length - 1 - i) % cada == 0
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

  final List<({EstadoPedido estado, int valor})> partes;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final conDatos = partes.where((p) => p.valor > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 22,
            child: total == 0
                ? ColoredBox(color: colores.outlineVariant)
                : Row(
                    // Sin esto cada parte queda sin alto y no se ve.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, p) in conDatos.indexed) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: p.valor,
                          child: ColoredBox(color: p.estado.barra),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        for (final (i, p) in partes.indexed) ...[
          if (i > 0) Divider(height: 1, color: colores.outlineVariant),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: p.estado.barra,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    p.estado.plural,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                Text(
                  '${p.valor} · ${_porciento(total == 0 ? 0 : p.valor / total)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: p.estado.texto,
                  ),
                ),
              ],
            ),
          ),
        ],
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
    if (filas.isEmpty) return Text('Todavía no hay datos.'.tr);
    final maximo = filas.first.valor == 0 ? 1 : filas.first.valor;
    return Column(
      children: [
        for (final f in filas)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        f.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      f.texto,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                _BarraFina(parte: f.valor / maximo, color: color),
              ],
            ),
          ),
      ],
    );
  }
}
