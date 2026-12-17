import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../models/producto.dart';
import '../carga_datos.dart';
import 'metricas_admin.dart';
import '../../l10n/traductor.dart';

// Las cinco secciones del panel del administrador.

String _dolares(Object? centavos) =>
    '\$${((centavos as int) / 100).toStringAsFixed(2).replaceAll('.', ',')}';

String _fecha(Object? texto) {
  final f = DateTime.parse(texto as String).toLocal();
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(f.day)}/${dos(f.month)}/${f.year}';
}

/// La API manda el nombre interno de la categoría (sin tildes).
String _categoria(Object? nombre) =>
    Categoria.values.asNameMap()[nombre]?.etiqueta ?? '$nombre';

Map<String, String> get _roles => {
  'productor': 'Productor'.tr,
  'comprador': 'Comprador'.tr,
  'admin': 'Administrador'.tr,
};

Map<String, String> get _estados => {
  'enviado': 'Enviados'.tr,
  'confirmado': 'Confirmados'.tr,
  'rechazado': 'Rechazados'.tr,
  'entregado': 'Entregados'.tr,
};

Map<String, String> get _acciones => {
  'desactivar_cuenta': 'Cuenta desactivada'.tr,
  'activar_cuenta': 'Cuenta reactivada'.tr,
  'ocultar_producto': 'Producto ocultado'.tr,
  'mostrar_producto': 'Producto mostrado'.tr,
};

class VistaResumen extends StatelessWidget {
  const VistaResumen({super.key, required this.api});

  final ApiAdmin api;

  @override
  Widget build(
    BuildContext context,
  ) => CargaDatos<({Fila resumen, List<Fila> pedidos})>(
    // El resumen trae los conteos; la lista de pedidos, lo de las métricas.
    cargar: () async {
      final (resumen, pedidos) = await (api.resumen(), api.pedidos()).wait;
      return (resumen: resumen, pedidos: pedidos);
    },
    estaVacio: (_) => false,
    textoCarga: 'Cargando el resumen…'.tr,
    tituloVacio: '',
    textoVacio: '',
    conDatos: (context, datos) {
      final r = datos.resumen;
      final pedidos = r['pedidos'] as Map;
      final titulo = Theme.of(context).textTheme.titleMedium;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Cifra('Productores'.tr, '${r['productores']}'),
              _Cifra('Compradores'.tr, '${r['compradores']}'),
              _Cifra('Productos publicados'.tr, '${r['productos_publicados']}'),
              _Cifra('Productos ocultos'.tr, '${r['productos_ocultos']}'),
            ],
          ),
          const SizedBox(height: 20),
          Text('Pedidos'.tr, style: titulo),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final e in _estados.entries)
                _Cifra(e.value, '${pedidos[e.key]}'),
              _Cifra('Entregado'.tr, _dolares(r['total_entregado_centavos'])),
            ],
          ),
          const SizedBox(height: 6),
          Text('La app no cobra: es la suma de los pedidos entregados.'.tr),
          const SizedBox(height: 24),
          Text('Métricas'.tr, style: titulo),
          const SizedBox(height: 8),
          PanelMetricas(metricas: Metricas.desde(datos.pedidos)),
        ],
      );
    },
  );
}

class _Cifra extends StatelessWidget {
  const _Cifra(this.titulo, this.valor);

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Container(
      width: 154,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tema.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: tema.textTheme.headlineMedium!.copyWith(
              color: tema.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(titulo),
        ],
      ),
    );
  }
}

/// Lista con buscador. [texto] es en lo que se busca.
class _Lista extends StatefulWidget {
  const _Lista({
    required this.cargar,
    required this.texto,
    required this.fila,
    required this.vacio,
    this.buscar = true,
  });

  final Future<List<Fila>> Function() cargar;
  final String Function(Fila) texto;
  final Widget Function(BuildContext, Fila) fila;
  final String vacio;
  final bool buscar;

  @override
  State<_Lista> createState() => _ListaState();
}

class _ListaState extends State<_Lista> {
  String _busqueda = '';

  @override
  Widget build(BuildContext context) => CargaDatos<List<Fila>>(
    cargar: widget.cargar,
    estaVacio: (filas) => filas.isEmpty,
    textoCarga: 'Cargando…'.tr,
    tituloVacio: widget.vacio,
    textoVacio: '',
    conDatos: (context, filas) {
      final visibles = [
        for (final f in filas)
          if (widget.texto(f).toLowerCase().contains(_busqueda)) f,
      ];
      return Column(
        children: [
          if (widget.buscar)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(
                key: const Key('buscar_admin'),
                decoration: InputDecoration(
                  hintText: 'Buscar'.tr,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (t) =>
                    setState(() => _busqueda = t.trim().toLowerCase()),
              ),
            ),
          Expanded(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (visibles.isEmpty) Text('Nada coincide.'.tr),
                for (final f in visibles) widget.fila(context, f),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// Tarjeta de una fila: título, líneas de detalle y, si hay, un botón.
class _Ficha extends StatelessWidget {
  const _Ficha({required this.titulo, required this.lineas, this.boton});

  final String titulo;
  final List<String> lineas;
  final Widget? boton;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleMedium),
          for (final linea in lineas) Text(linea),
          if (boton != null)
            Align(alignment: Alignment.centerRight, child: boton),
        ],
      ),
    ),
  );
}

class VistaUsuarios extends StatelessWidget {
  const VistaUsuarios({super.key, required this.api, required this.alCambiar});

  final ApiAdmin api;
  final ValueChanged<Fila> alCambiar;

  @override
  Widget build(BuildContext context) => _Lista(
    cargar: api.usuarios,
    vacio: 'No hay usuarios'.tr,
    texto: (u) =>
        '${u['nombre']} ${u['correo']} ${(u['local'] as Map?)?['nombre_local']}',
    fila: (context, u) {
      final local = u['local'] as Map?;
      final activo = u['activo'] == true;
      return _Ficha(
        titulo: '${u['nombre']}',
        lineas: [
          '${u['correo']}',
          '{0} · desde el {1} · {2}'.trCon([
            _roles[u['rol']],
            _fecha(u['creado_en']),
            activo ? 'Activa'.tr : 'Desactivada'.tr,
          ]),
          if (local != null) ...[
            '${local['nombre_local']} (${local['tipo']}), ${local['origen']}',
            if ('${local['historia']}'.isNotEmpty) '${local['historia']}',
          ],
        ],
        boton: u['rol'] == 'admin'
            ? null
            : TextButton(
                onPressed: () => alCambiar(u),
                child: Text(activo ? 'Desactivar'.tr : 'Reactivar'.tr),
              ),
      );
    },
  );
}

class VistaProductos extends StatelessWidget {
  const VistaProductos({super.key, required this.api, required this.alCambiar});

  final ApiAdmin api;
  final ValueChanged<Fila> alCambiar;

  @override
  Widget build(BuildContext context) => _Lista(
    cargar: api.productos,
    vacio: 'No hay productos'.tr,
    texto: (p) => '${p['nombre']} ${p['productor']} ${p['categoria']}',
    fila: (context, p) {
      final bloqueado = p['bloqueado'] == true;
      return _Ficha(
        titulo: '${p['nombre']}',
        lineas: [
          '${p['productor']} · ${_categoria(p['categoria'])}',
          '{0} por {1} · quedan {2}'.trCon([
            _dolares(p['precio_centavos']),
            p['unidad'],
            p['cantidad_disponible'],
          ]),
          'Publicado el {0}'.trCon([_fecha(p['creado_en'])]),
          if (bloqueado)
            'Oculto por administración'.tr
          else if (p['publicado'] != true)
            'Retirado por el productor'.tr,
        ],
        boton: TextButton(
          onPressed: () => alCambiar(p),
          child: Text(bloqueado ? 'Mostrar'.tr : 'Ocultar'.tr),
        ),
      );
    },
  );
}

class VistaPedidos extends StatelessWidget {
  const VistaPedidos({super.key, required this.api});

  final ApiAdmin api;

  @override
  Widget build(BuildContext context) => _Lista(
    cargar: api.pedidos,
    vacio: 'No hay pedidos'.tr,
    texto: (p) =>
        '${p['producto']} ${p['comprador']} ${p['productor']} ${p['estado']}',
    fila: (context, p) => _Ficha(
      titulo: '${p['producto']}',
      lineas: [
        '${p['cantidad']} × ${p['unidad']} · ${_dolares(p['total_centavos'])}'
            ' · ${p['estado']}',
        'Compró {0} a {1}'.trCon([p['comprador'], p['productor']]),
        _fecha(p['creado_en']),
      ],
    ),
  );
}

class VistaRegistro extends StatelessWidget {
  const VistaRegistro({super.key, required this.api});

  final ApiAdmin api;

  @override
  Widget build(BuildContext context) => _Lista(
    cargar: api.acciones,
    vacio: 'Todavía no hay acciones'.tr,
    buscar: false,
    texto: (a) => '',
    fila: (context, a) => _Ficha(
      titulo: '${_acciones[a['accion']]}: ${a['objetivo']}',
      lineas: [
        if ('${a['motivo']}'.isNotEmpty) 'Motivo: {0}'.trCon([a['motivo']]),
        '${a['admin']} · ${_fecha(a['creado_en'])}',
      ],
    ),
  );
}
