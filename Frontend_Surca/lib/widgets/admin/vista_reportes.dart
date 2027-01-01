import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/api_admin.dart';
import '../../data/compartir/compartidor.dart';
import '../../data/descargar.dart';
import '../../l10n/traductor.dart';
import '../aviso_flotante.dart';
import 'datos_admin.dart';
import 'estrellas_admin.dart';
import 'piezas_admin.dart';

/// Una celda de CSV. El apóstrofo evita que Excel la tome como fórmula.
String _celda(String v) {
  final seguro = RegExp(r'^[=+\-@\t\r]').hasMatch(v) ? "'$v" : v;
  return '"${seguro.replaceAll('"', '""')}"';
}

String _csv(List<List<String>> filas) =>
    filas.map((f) => f.map(_celda).join(';')).join('\r\n');

/// Los reportes: cuánto vendió cada productor, cómo van los pedidos y qué se
/// pide más.
class VistaReportes extends StatelessWidget {
  const VistaReportes({
    super.key,
    required this.usuarios,
    required this.pedidos,
    this.cabeza,
  });

  final List<Fila> usuarios;

  /// Los del período elegido.
  final List<Fila> pedidos;
  final Widget? cabeza;

  List<List<String>> _ventas() {
    final filas = <(int, List<String>)>[];
    for (final u in usuarios.where((u) => u['rol'] == 'productor')) {
      final suyos = pedidos.where((p) => p['productor_id'] == u['id']).toList();
      final entregados = suyos.where((p) => p['estado'] == 'entregado');
      final vendido = entregados.fold<int>(
        0,
        (suma, p) => suma + (p['total_centavos'] as num).toInt(),
      );
      filas.add((
        vendido,
        [
          '${(u['local'] as Map?)?['nombre_local'] ?? u['nombre']}',
          '${suyos.length}',
          '${entregados.length}',
          dolares(vendido),
          textoCalificacion(u),
        ],
      ));
    }
    filas.sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final f in filas) f.$2];
  }

  List<List<String>> _masPedidos() {
    final cantidades = <String, int>{};
    final unidades = <String, String>{};
    for (final p in pedidos.where((p) => p['estado'] != 'rechazado')) {
      final nombre = '${p['producto']}';
      cantidades[nombre] =
          (cantidades[nombre] ?? 0) + (p['cantidad'] as num).toInt();
      unidades[nombre] = '${p['unidad']}';
    }
    final orden = cantidades.keys.toList()
      ..sort((a, b) => cantidades[b]!.compareTo(cantidades[a]!));
    return [
      for (final n in orden) [n, '${cantidades[n]}', unidades[n]!],
    ];
  }

  Future<void> _exportar(
    BuildContext context,
    String nombre,
    List<List<String>> filas,
  ) async {
    final capa = Overlay.of(context, rootOverlay: true);
    final texto = _csv(filas);
    // La marca inicial hace que Excel lea bien las tildes.
    if (descargarCsv('$nombre.csv', '\uFEFF$texto')) {
      mostrarAvisoEn(
        capa,
        'Descargado: {0}'.trCon(['$nombre.csv']),
        tipo: TipoAviso.exito,
      );
      return;
    }
    // En el teléfono se comparte como texto.
    final compartidor = Compartidor.instancia;
    if (compartidor.hayMenu && await compartidor.abrirMenu(texto)) return;
    await Clipboard.setData(ClipboardData(text: texto));
    mostrarAvisoEn(capa, 'Reporte copiado'.tr, tipo: TipoAviso.exito);
  }

  @override
  Widget build(BuildContext context) {
    final estados = EstadoPedido.todos(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        ?cabeza,
        _reporte(
          context,
          clave: 'ventas',
          titulo: 'Ventas por productor'.tr,
          columnas: [
            'Productor'.tr,
            'Pedidos'.tr,
            'Entregados'.tr,
            'Vendido'.tr,
            'Calificación'.tr,
          ],
          filas: _ventas(),
        ),
        const SizedBox(height: 14),
        _reporte(
          context,
          clave: 'estados',
          titulo: 'Pedidos por estado'.tr,
          columnas: ['Estado'.tr, 'Pedidos'.tr],
          filas: [
            for (final clave in const [
              'enviado',
              'confirmado',
              'rechazado',
              'entregado',
            ])
              [
                estados[clave]!.plural,
                '${pedidos.where((p) => p['estado'] == clave).length}',
              ],
          ],
        ),
        const SizedBox(height: 14),
        _reporte(
          context,
          clave: 'productos',
          titulo: 'Productos más pedidos'.tr,
          columnas: ['Producto'.tr, 'Cantidad'.tr, 'Unidad'.tr],
          filas: _masPedidos(),
        ),
      ],
    );
  }

  Widget _reporte(
    BuildContext context, {
    required String clave,
    required String titulo,
    required List<String> columnas,
    required List<List<String>> filas,
  }) => TarjetaAdmin(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            Text(titulo, style: letraTitulo(context, 18)),
            BotonBorde(
              key: Key('exportar_$clave'),
              compacto: true,
              texto: 'Exportar CSV'.tr,
              icono: Icons.download_outlined,
              alPulsar: filas.isEmpty
                  ? null
                  : () => _exportar(context, 'surca_$clave', [
                      columnas,
                      ...filas,
                    ]),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (filas.isEmpty)
          Text('No hay pedidos'.tr)
        else
          // En el teléfono la tabla se desliza de lado.
          LayoutBuilder(
            builder: (context, medidas) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: medidas.maxWidth),
                child: DataTable(
                  horizontalMargin: 0,
                  columnSpacing: 22,
                  columns: [
                    for (final n in columnas)
                      DataColumn(
                        label: Text(n, style: letraTenue(context, 12.5)),
                      ),
                  ],
                  rows: [
                    for (final f in filas)
                      DataRow(cells: [for (final v in f) DataCell(Text(v))]),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
