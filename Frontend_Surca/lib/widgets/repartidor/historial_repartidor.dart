import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../data/entrega_ejemplo.dart';
import '../../data/historial_mes.dart';
import '../../l10n/traductor.dart';
import '../aviso_flotante.dart';

/// Kilómetros como se escriben aquí: "12,6 km".
String kilometros(double km) =>
    '${km.toStringAsFixed(1).replaceAll('.', ',')} km';

const _meses = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', //
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
];

/// Las entregas terminadas hoy: el resumen arriba, un buscador, una tarjeta por
/// pedido y el total del día. Los datos son simulados.
class HistorialRepartidor extends StatefulWidget {
  const HistorialRepartidor({super.key, required this.hoy, this.real = false});

  /// Con pedidos de la base no hay meses ni kilómetros de ejemplo.
  final bool real;

  final List<EntregaHecha> hoy;

  @override
  State<HistorialRepartidor> createState() => _HistorialRepartidorState();
}

class _HistorialRepartidorState extends State<HistorialRepartidor> {
  final _buscar = TextEditingController();

  /// El mes consultado; sin ninguno se ve el día de hoy.
  ResumenMes? _mes;
  bool _consultando = false;

  /// [atras] meses antes del actual; con -1 se vuelve a hoy, sin consultar.
  Future<void> _elegir(int atras) async {
    if (atras < 0) {
      setState(() => _mes = null);
      return;
    }
    final ahora = DateTime.now();
    final elegido = DateTime(ahora.year, ahora.month - atras);
    final falta = LimiteConsultas.historial.intentar();
    if (falta != null) {
      mostrarAvisoFlotante(
        context,
        'Hiciste varias consultas seguidas. Espera {0} segundos.'.trCon([
          (falta.inMilliseconds / 1000).ceil(),
        ]),
        tipo: TipoAviso.error,
      );
      return;
    }
    setState(() => _consultando = true);
    final resumen = await consultarMes(elegido);
    if (!mounted) return;
    setState(() {
      _mes = resumen;
      _consultando = false;
    });
  }

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  List<EntregaHecha> get _encontradas {
    final texto = _buscar.text.trim().toLowerCase().replaceAll('#', '');
    if (texto.isEmpty) return widget.hoy;
    return [
      for (final e in widget.hoy)
        if ('${e.numero} ${e.finca} ${e.destino} ${e.productos}'
            .toLowerCase()
            .contains(texto))
          e,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hoy = widget.hoy;
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final ganado = hoy.fold(0, (suma, e) => suma + e.envioCentavos);
    final recorrido = hoy.fold(0.0, (suma, e) => suma + e.km);
    final ahora = DateTime.now();
    final encontradas = _encontradas;

    final mes = _mes;
    final periodo = _Periodo(
      texto: mes == null
          ? 'Hoy, {0}'.trCon(['${ahora.day} ${_meses[ahora.month - 1].tr}'])
          : _nombreMes(mes.mes),
      consultando: _consultando,
      alElegir: _elegir,
    );
    if (mes != null) return _VistaMes(mes, periodo: periodo);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, cifra) in [
                (
                  Icons.local_shipping_outlined,
                  '${hoy.length}',
                  'Entregas hoy',
                ),
                (
                  Icons.account_balance_wallet_outlined,
                  dinero(ganado),
                  'Ganado hoy',
                ),
                if (!widget.real)
                  (
                    Icons.route_outlined,
                    kilometros(recorrido),
                    'Recorrido hoy',
                  ),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _Cifra(
                    icono: cifra.$1,
                    valor: cifra.$2,
                    nombre: cifra.$3.tr,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'Entregas de hoy'.tr,
                style: TextStyle(
                  fontFamily: 'NotoSerif',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (!widget.real) periodo,
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '({0} completadas)'.trCon([hoy.length]),
          style: tema.bodyMedium!.copyWith(color: colores.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('buscar_entrega'),
          controller: _buscar,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Buscar pedido...'.tr,
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: colores.surfaceContainerLow,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colores.outlineVariant),
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        for (final e in encontradas) ...[
          const SizedBox(height: 12),
          _Entrega(e),
        ],
        if (encontradas.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'No hay pedidos con esa búsqueda.'.tr,
              textAlign: TextAlign.center,
              style: tema.bodyMedium,
            ),
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colores.primaryContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colores.outlineVariant),
          ),
          child: Text(
            'Total de hoy: {0} viajes • {1} acumulados'.trCon([
              hoy.length,
              dinero(ganado),
            ]),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colores.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

String _nombreMes(DateTime mes) =>
    '${const [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', //
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
    ][mes.month - 1].tr} ${mes.year}';

/// El botón de la fecha: despliega hoy y los últimos tres meses.
class _Periodo extends StatelessWidget {
  const _Periodo({
    required this.texto,
    required this.consultando,
    required this.alElegir,
  });

  final String texto;
  final bool consultando;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final ahora = DateTime.now();
    return PopupMenuButton<int>(
      key: const Key('elegir_periodo'),
      // Mientras el servidor responde no se puede volver a pedir.
      enabled: !consultando,
      tooltip: 'Consultar por mes'.tr,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onSelected: alElegir,
      itemBuilder: (context) {
        // La misma letra del resto de la pantalla, no la de los títulos.
        final letra = Theme.of(context).textTheme.bodyMedium!
            .copyWith(fontSize: 15, fontWeight: FontWeight.w600);
        return [
          PopupMenuItem(
            value: -1,
            height: 40,
            child: Text('Hoy'.tr, style: letra),
          ),
          const PopupMenuDivider(),
          for (var atras = 0; atras < 3; atras++)
            PopupMenuItem(
              key: Key('mes_$atras'),
              value: atras,
              height: 40,
              child: Text(
                _nombreMes(DateTime(ahora.year, ahora.month - atras)),
                style: letra,
              ),
            ),
        ];
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: colores.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colores.outlineVariant, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (consultando)
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                Icons.calendar_month_outlined,
                size: 18,
                color: colores.primary,
              ),
            const SizedBox(width: 6),
            Text(
              texto,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colores.onSurface,
              ),
            ),
            Icon(
              Icons.expand_more_rounded,
              size: 20,
              color: colores.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// El resumen de un mes consultado, por semanas.
class _VistaMes extends StatelessWidget {
  const _VistaMes(this.resumen, {required this.periodo});

  final ResumenMes resumen;
  final Widget periodo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tenue = TextStyle(fontSize: 13, color: colores.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Cifra(
                  icono: Icons.local_shipping_outlined,
                  valor: '${resumen.entregas}',
                  nombre: 'Entregas'.tr,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Cifra(
                  icono: Icons.account_balance_wallet_outlined,
                  valor: dinero(resumen.ganadoCentavos),
                  nombre: 'Ganado'.tr,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Cifra(
                  icono: Icons.route_outlined,
                  valor: kilometros(resumen.km),
                  nombre: 'Recorrido'.tr,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'Por semana'.tr,
                style: TextStyle(
                  fontFamily: 'NotoSerif',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            periodo,
          ],
        ),
        const SizedBox(height: 4),
        Text('Datos simulados.'.tr, style: tenue),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: colores.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colores.outlineVariant, width: 1.5),
          ),
          child: Column(
            children: [
              for (final (i, entregas) in resumen.semanas.indexed) ...[
                if (i > 0) Divider(height: 1, color: colores.outlineVariant),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Semana {0}'.trCon([i + 1]),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '{0} entregas'.trCon([entregas]),
                              style: tenue,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        dinero(entregas * costoEnvioSimuladoCentavos),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colores.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Los productos de un pedido, uno por renglón.
class _Productos extends StatelessWidget {
  const _Productos(this.texto, {required this.tamano, this.peso});

  /// Como viene del pedido: separados por " • ".
  final String texto;
  final double tamano;
  final FontWeight? peso;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(fontSize: tamano, fontWeight: peso);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final producto in texto.split(' • '))
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text('• $producto', style: estilo),
          ),
      ],
    );
  }
}

/// Un cuadro del resumen. Si queda angosto, el ícono va arriba.
class _Cifra extends StatelessWidget {
  const _Cifra({
    required this.icono,
    required this.valor,
    required this.nombre,
  });

  final IconData icono;
  final String valor;
  final String nombre;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: colores.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icono, size: 20, color: colores.onPrimaryContainer),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valor,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: colores.onSurface,
              ),
            ),
          ),
          Text(
            nombre,
            style: TextStyle(fontSize: 12, color: colores.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Pastilla extends StatelessWidget {
  const _Pastilla({
    required this.icono,
    required this.texto,
    required this.fondo,
    required this.letra,
  });

  final IconData icono;
  final String texto;
  final Color fondo;
  final Color letra;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: fondo,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 15, color: letra),
        const SizedBox(width: 5),
        Flexible(
          child: Text(texto, style: TextStyle(fontSize: 13, color: letra)),
        ),
      ],
    ),
  );
}

/// La tarjeta de un pedido entregado.
class _Entrega extends StatelessWidget {
  const _Entrega(this.e);

  final EntregaHecha e;

  Widget _lugar(
    BuildContext context,
    IconData icono,
    Color color,
    String lugar,
    String papel,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icono, size: 20, color: color),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lugar,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            Text(
              papel,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  void _detalles(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pedido #{0}'.trCon([e.numero]),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final (titulo, valor) in [
                ('Origen', e.finca),
                ('Destino', e.destino),
                ('Productos', e.productos),
                ('Hora de entrega', e.hora),
                if (e.km > 0) ('Distancia', kilometros(e.km)),
                ('Ganancia', dinero(e.envioCentavos)),
              ])
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo.tr,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (titulo == 'Productos')
                        _Productos(valor, tamano: 16, peso: FontWeight.w600)
                      else
                        Text(
                          valor,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final numero = Text(
      'Pedido #{0}'.trCon([e.numero]),
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    );
    final cuando = _Pastilla(
      icono: Icons.schedule_rounded,
      texto: e.km == 0 ? e.hora : '${e.hora} • ${kilometros(e.km)}',
      fondo: colores.surfaceContainerHighest.withValues(alpha: 0.6),
      letra: colores.onSurfaceVariant,
    );
    final ganancia = Text(
      '+${dinero(e.envioCentavos)}',
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: colores.primary,
      ),
    );
    final estado = _Pastilla(
      icono: Icons.check_rounded,
      texto: 'Entregado'.tr,
      fondo: colores.primaryContainer,
      letra: colores.onPrimaryContainer,
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, espacio) => espacio.maxWidth >= 520
                ? Row(
                    children: [
                      numero,
                      const SizedBox(width: 10),
                      cuando,
                      const Spacer(),
                      ganancia,
                      const SizedBox(width: 10),
                      estado,
                    ],
                  )
                : Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [numero, ganancia],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(child: cuando),
                          const SizedBox(width: 8),
                          estado,
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 10),
          _lugar(
            context,
            Icons.agriculture_outlined,
            colores.primary,
            e.finca,
            'Origen'.tr,
          ),
          const SizedBox(height: 6),
          _lugar(
            context,
            Icons.location_on_rounded,
            colores.error,
            e.destino,
            'Destino'.tr,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 18,
                color: colores.secondary,
              ),
              const SizedBox(width: 10),
              Expanded(child: _Productos(e.productos, tamano: 14)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _detalles(context),
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge!
                    .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                visualDensity: VisualDensity.compact,
              ),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text('Ver detalles'.tr),
            ),
          ),
        ],
      ),
    );
  }
}
