import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../models/producto.dart';
import '../carga_datos.dart';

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

const _roles = {
  'productor': 'Productor',
  'comprador': 'Comprador',
  'admin': 'Administrador',
};

const _estados = {
  'enviado': 'Enviados',
  'confirmado': 'Confirmados',
  'rechazado': 'Rechazados',
  'entregado': 'Entregados',
};

const _acciones = {
  'desactivar_cuenta': 'Cuenta desactivada',
  'activar_cuenta': 'Cuenta reactivada',
  'ocultar_producto': 'Producto ocultado',
  'mostrar_producto': 'Producto mostrado',
};

class VistaResumen extends StatelessWidget {
  const VistaResumen({super.key, required this.api});

  final ApiAdmin api;

  @override
  Widget build(BuildContext context) => CargaDatos<Fila>(
    cargar: api.resumen,
    estaVacio: (_) => false,
    textoCarga: 'Cargando el resumen…',
    tituloVacio: '',
    textoVacio: '',
    conDatos: (context, r) {
      final pedidos = r['pedidos'] as Map;
      final masPedidos = (r['mas_pedidos'] as List).cast<Map>();
      final titulo = Theme.of(context).textTheme.titleMedium;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Cifra('Productores', '${r['productores']}'),
              _Cifra('Compradores', '${r['compradores']}'),
              _Cifra('Productos publicados', '${r['productos_publicados']}'),
              _Cifra('Productos ocultos', '${r['productos_ocultos']}'),
            ],
          ),
          const SizedBox(height: 20),
          Text('Pedidos', style: titulo),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final e in _estados.entries)
                _Cifra(e.value, '${pedidos[e.key]}'),
              _Cifra('Entregado', _dolares(r['total_entregado_centavos'])),
            ],
          ),
          const SizedBox(height: 6),
          const Text('La app no cobra: es la suma de los pedidos entregados.'),
          const SizedBox(height: 20),
          Text('Productos más pedidos', style: titulo),
          if (masPedidos.isEmpty) const Text('Todavía no hay pedidos.'),
          for (final p in masPedidos)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${p['producto']}'),
              trailing: Text('${p['cantidad']} × ${p['unidad']}'),
            ),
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
    textoCarga: 'Cargando…',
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
                decoration: const InputDecoration(
                  hintText: 'Buscar',
                  prefixIcon: Icon(Icons.search_rounded),
                  border: OutlineInputBorder(),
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
                if (visibles.isEmpty) const Text('Nada coincide.'),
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
    vacio: 'No hay usuarios',
    texto: (u) =>
        '${u['nombre']} ${u['correo']} ${(u['local'] as Map?)?['nombre_local']}',
    fila: (context, u) {
      final local = u['local'] as Map?;
      final activo = u['activo'] == true;
      return _Ficha(
        titulo: '${u['nombre']}',
        lineas: [
          '${u['correo']}',
          '${_roles[u['rol']]} · desde el ${_fecha(u['creado_en'])}'
              ' · ${activo ? 'Activa' : 'Desactivada'}',
          if (local != null) ...[
            '${local['nombre_local']} (${local['tipo']}), ${local['origen']}',
            if ('${local['historia']}'.isNotEmpty) '${local['historia']}',
          ],
        ],
        boton: u['rol'] == 'admin'
            ? null
            : TextButton(
                onPressed: () => alCambiar(u),
                child: Text(activo ? 'Desactivar' : 'Reactivar'),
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
    vacio: 'No hay productos',
    texto: (p) => '${p['nombre']} ${p['productor']} ${p['categoria']}',
    fila: (context, p) {
      final bloqueado = p['bloqueado'] == true;
      return _Ficha(
        titulo: '${p['nombre']}',
        lineas: [
          '${p['productor']} · ${_categoria(p['categoria'])}',
          '${_dolares(p['precio_centavos'])} por ${p['unidad']}'
              ' · quedan ${p['cantidad_disponible']}',
          'Publicado el ${_fecha(p['creado_en'])}',
          if (bloqueado)
            'Oculto por administración'
          else if (p['publicado'] != true)
            'Retirado por el productor',
        ],
        boton: TextButton(
          onPressed: () => alCambiar(p),
          child: Text(bloqueado ? 'Mostrar' : 'Ocultar'),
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
    vacio: 'No hay pedidos',
    texto: (p) =>
        '${p['producto']} ${p['comprador']} ${p['productor']} ${p['estado']}',
    fila: (context, p) => _Ficha(
      titulo: '${p['producto']}',
      lineas: [
        '${p['cantidad']} × ${p['unidad']} · ${_dolares(p['total_centavos'])}'
            ' · ${p['estado']}',
        'Compró ${p['comprador']} a ${p['productor']}',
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
    vacio: 'Todavía no hay acciones',
    buscar: false,
    texto: (a) => '',
    fila: (context, a) => _Ficha(
      titulo: '${_acciones[a['accion']]}: ${a['objetivo']}',
      lineas: [
        if ('${a['motivo']}'.isNotEmpty) 'Motivo: ${a['motivo']}',
        '${a['admin']} · ${_fecha(a['creado_en'])}',
      ],
    ),
  );
}
