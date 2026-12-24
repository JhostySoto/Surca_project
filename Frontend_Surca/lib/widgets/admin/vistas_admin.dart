import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';
import '../../models/producto.dart';
import '../aviso_flotante.dart';
import '../icono_alimento.dart';
import 'datos_admin.dart';
import 'piezas_admin.dart';

// Usuarios, Productos, Pedidos y Registro del panel del administrador.
// [cabeza] es lo que va arriba de la lista en el teléfono (el buscador).

/// La API manda el nombre interno de la categoría (sin tildes).
String _categoria(Object? nombre) =>
    Categoria.values.asNameMap()[nombre]?.etiqueta ?? '$nombre';

Map<String, String> get _roles => {
  'productor': 'Productor'.tr,
  'comprador': 'Consumidor'.tr,
  'repartidor': 'Repartidor'.tr,
  'admin': 'Administrador'.tr,
};

String nombreAccion(Object? accion) => switch (accion) {
  'desactivar_cuenta' => 'Cuenta desactivada'.tr,
  'activar_cuenta' => 'Cuenta reactivada'.tr,
  'ocultar_producto' => 'Producto ocultado'.tr,
  'mostrar_producto' => 'Producto mostrado'.tr,
  'aprobar_producto' => 'Foto aprobada'.tr,
  'rechazar_producto' => 'Foto rechazada'.tr,
  _ => '$accion',
};

bool _coincide(String busqueda, List<Object?> textos) =>
    textos.join(' ').toLowerCase().contains(busqueda.trim().toLowerCase());

bool usuarioCoincide(Fila u, String busqueda) => _coincide(busqueda, [
  u['nombre'],
  u['correo'],
  _roles[u['rol']],
  (u['local'] as Map?)?['nombre_local'],
]);

bool productoCoincide(Fila p, String busqueda) => _coincide(busqueda, [
  p['nombre'],
  p['productor'],
  _categoria(p['categoria']),
]);

bool pedidoCoincide(Fila p, String busqueda) =>
    _coincide(busqueda, [p['producto'], p['comprador'], p['productor']]);

/// Lista en columnas parejas, con filtros y, a la derecha, un orden.
class _Lista extends StatefulWidget {
  const _Lista({
    required this.filas,
    required this.filtros,
    required this.tarjeta,
    required this.vacio,
    this.cabeza,
    this.ordenes = const [],
    this.filtroInicial = 0,
    this.maxColumnas = 3,
    this.grupos = const [],
    this.estilos = const [],
  });

  /// Uno por filtro; ver [Filtros.estilos].
  final List<EstiloFiltro> estilos;

  /// Con "Todos" elegido, la lista se divide en estos grupos con su título.
  final List<(String, EstiloFiltro, bool Function(Fila))> grupos;

  final int maxColumnas;
  final Widget? cabeza;
  final List<Fila> filas;

  /// El primero es "Todos".
  final List<(String, bool Function(Fila))> filtros;

  /// Formas de ordenar. Sin ellas se respeta el orden que llega.
  final List<(String, int Function(Fila, Fila))> ordenes;
  final Widget Function(BuildContext, Fila) tarjeta;
  final String vacio;
  final int filtroInicial;

  @override
  State<_Lista> createState() => _ListaState();
}

class _ListaState extends State<_Lista> {
  late int _filtro = widget.filtroInicial;
  int _orden = 0;

  @override
  Widget build(BuildContext context) {
    final visibles = widget.filas.where(widget.filtros[_filtro].$2).toList();
    if (widget.ordenes.isNotEmpty) visibles.sort(widget.ordenes[_orden].$2);
    return LayoutBuilder(
      builder: (context, medidas) {
        final ancho = medidas.maxWidth;
        final columnas = ancho >= 1080 && widget.maxColumnas >= 3
            ? 3
            : ancho >= 640
            ? 2
            : 1;
        // Cada renglón es el título de un grupo o una fila de tarjetas.
        final renglones = <Object>[];
        void agregar(List<Fila> lista) {
          for (var i = 0; i < lista.length; i += columnas) {
            renglones.add(lista.skip(i).take(columnas).toList());
          }
        }

        if (widget.grupos.isEmpty || _filtro != 0) {
          agregar(visibles);
        } else {
          final sinGrupo = [...visibles];
          for (final (titulo, estilo, esDelGrupo) in widget.grupos) {
            final delGrupo = visibles.where(esDelGrupo).toList();
            if (delGrupo.isEmpty) continue;
            renglones.add(_Titulo(titulo, estilo, delGrupo.length));
            agregar(delGrupo);
            sinGrupo.removeWhere(esDelGrupo);
          }
          agregar(sinGrupo);
        }
        final filtros = Filtros(
          opciones: [
            for (final f in widget.filtros)
              (f.$1, widget.filas.where(f.$2).length),
          ],
          actual: _filtro,
          alElegir: (i) => setState(() => _filtro = i),
          estilos: widget.estilos,
        );
        final orden = widget.ordenes.isEmpty
            ? null
            : Desplegable<int>(
                key: const Key('orden_admin'),
                valor: _orden,
                icono: Icons.swap_vert_rounded,
                opciones: [
                  for (final (i, o) in widget.ordenes.indexed) (i, o.$1),
                ],
                alElegir: (i) => setState(() => _orden = i),
              );
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: 1 + (renglones.isEmpty ? 1 : renglones.length),
          itemBuilder: (context, i) {
            if (i == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ?widget.cabeza,
                    if (orden == null || ancho < 640) ...[
                      filtros,
                      if (orden != null) ...[const SizedBox(height: 10), orden],
                    ] else
                      Row(
                        children: [
                          Expanded(child: filtros),
                          const SizedBox(width: 12),
                          orden,
                        ],
                      ),
                  ],
                ),
              );
            }
            if (renglones.isEmpty) {
              return _SinNada(
                widget.filas.isEmpty ? widget.vacio : 'Nada coincide.'.tr,
              );
            }
            final renglon = renglones[i - 1];
            if (renglon is _Titulo) return renglon;
            return FilaPareja(
              columnas: columnas,
              hijos: [
                for (final f in renglon as List<Fila>)
                  widget.tarjeta(context, f),
              ],
            );
          },
        );
      },
    );
  }
}

/// Encabezado de un grupo de la lista: su ícono, su nombre y cuántos son.
class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, this.estilo, this.cuantos);

  final String texto;
  final EstiloFiltro estilo;
  final int cuantos;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 10),
    child: Row(
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: estilo.color.withValues(alpha: 0.15),
          child: Icon(estilo.icono, size: 17, color: estilo.color),
        ),
        const SizedBox(width: 8),
        Text(
          texto,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: estilo.color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: estilo.color.withValues(alpha: 0.3))),
        const SizedBox(width: 10),
        Pastilla(
          '$cuantos',
          fondo: estilo.color.withValues(alpha: 0.15),
          letra: estilo.color,
        ),
      ],
    ),
  );
}

class _SinNada extends StatelessWidget {
  const _SinNada(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => TarjetaAdmin(
    child: Row(
      children: [
        Icon(
          Icons.inbox_outlined,
          color: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(texto)),
      ],
    ),
  );
}

/// Tarjeta de un usuario o un producto: ícono, nombre, etiquetas, datos con su
/// nombre y el botón abajo.
class _Ficha extends StatelessWidget {
  const _Ficha({
    required this.titulo,
    required this.icono,
    required this.etiquetas,
    required this.datos,
    this.boton,
  });

  final String titulo;
  final Widget icono;
  final List<Widget> etiquetas;
  final List<(String, String)> datos;
  final Widget? boton;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return TarjetaAdmin(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colores.primaryContainer.withValues(
                  alpha: 0.6,
                ),
                child: icono,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(spacing: 6, runSpacing: 4, children: etiquetas),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final (nombre, valor) in datos)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 88,
                    child: Text(nombre, style: letraTenue(context, 13)),
                  ),
                  Expanded(
                    child: Text(valor, style: const TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ),
          if (boton != null) ...[const SizedBox(height: 8), boton!],
        ],
      ),
    );
  }
}

int _masReciente(Fila a, Fila b) =>
    '${b['creado_en']}'.compareTo('${a['creado_en']}');

int _porNombre(Fila a, Fila b) =>
    '${a['nombre']}'.toLowerCase().compareTo('${b['nombre']}'.toLowerCase());

Pastilla _pastillaVerde(BuildContext context, String texto) {
  final colores = Theme.of(context).colorScheme;
  return Pastilla(
    texto,
    fondo: colores.primaryContainer.withValues(alpha: 0.5),
    letra: colores.primary,
  );
}

Pastilla _pastillaRoja(BuildContext context, String texto) {
  final rojo = rojoAdmin(context);
  return Pastilla(texto, fondo: rojo.withValues(alpha: 0.12), letra: rojo);
}

/// Color de cada tipo de cuenta, igual en los recuadros y en las tarjetas.
EstiloFiltro _estiloRol(BuildContext context, Object? rol) {
  final colores = Theme.of(context).colorScheme;
  final noche = colores.brightness == Brightness.dark;
  return switch (rol) {
    'comprador' => (
      icono: Icons.shopping_basket_outlined,
      color: Color(noche ? 0xFF7FC8C0 : 0xFF1D6E68),
    ),
    'productor' => (
      icono: Icons.agriculture_outlined,
      color: colores.secondary,
    ),
    'repartidor' => (
      icono: Icons.two_wheeler_rounded,
      color: Color(noche ? 0xFFE6BE55 : 0xFF8A6100),
    ),
    _ => (icono: Icons.admin_panel_settings_outlined, color: colores.primary),
  };
}

const _tipos = <(String, String)>[
  ('Consumidores', 'comprador'),
  ('Productores', 'productor'),
  ('Repartidores', 'repartidor'),
];

class VistaUsuarios extends StatelessWidget {
  const VistaUsuarios({
    super.key,
    required this.usuarios,
    required this.alCambiar,
    this.cabeza,
  });

  final List<Fila> usuarios;
  final ValueChanged<Fila> alCambiar;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) => _Lista(
    cabeza: cabeza,
    filas: usuarios,
    vacio: 'No hay usuarios'.tr,
    filtros: [
      ('Todos'.tr, (_) => true),
      for (final (nombre, rol) in _tipos) (nombre.tr, (u) => u['rol'] == rol),
      ('Desactivadas'.tr, (u) => u['activo'] != true),
    ],
    estilos: [
      (
        icono: Icons.groups_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      for (final (_, rol) in _tipos) _estiloRol(context, rol),
      (icono: Icons.block_rounded, color: rojoAdmin(context)),
    ],
    grupos: [
      for (final (nombre, rol) in _tipos)
        (nombre.tr, _estiloRol(context, rol), (u) => u['rol'] == rol),
    ],
    ordenes: [
      ('Más recientes'.tr, _masReciente),
      ('Más antiguos'.tr, (a, b) => _masReciente(b, a)),
      ('Por nombre'.tr, _porNombre),
    ],
    tarjeta: (context, u) => _FichaUsuario(u, alCambiar),
  );
}

/// Un usuario en poco espacio: quién es arriba, sus datos con ícono y, abajo,
/// su tipo y el botón.
class _FichaUsuario extends StatelessWidget {
  const _FichaUsuario(this.usuario, this.alCambiar);

  final Fila usuario;
  final ValueChanged<Fila> alCambiar;

  @override
  Widget build(BuildContext context) {
    final u = usuario;
    final local = u['local'] as Map?;
    final activo = u['activo'] == true;
    final colores = Theme.of(context).colorScheme;
    final estilo = _estiloRol(context, u['rol']);
    Widget dato(IconData icono, String texto) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 15, color: colores.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: letraTenue(context, 12.5))),
        ],
      ),
    );
    return TarjetaAdmin(
      franja: estilo.color,
      relleno: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: estilo.color.withValues(alpha: 0.15),
                child: Icon(estilo.icono, size: 18, color: estilo.color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${u['nombre']}',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              activo
                  ? _pastillaVerde(context, 'Activa'.tr)
                  : _pastillaRoja(context, 'Desactivada'.tr),
            ],
          ),
          const SizedBox(height: 4),
          dato(Icons.mail_outline_rounded, '${u['correo']}'),
          dato(
            Icons.event_outlined,
            'desde el {0}'.trCon([fechaCorta(u['creado_en'])]),
          ),
          if (local != null) ...[
            dato(
              Icons.storefront_outlined,
              '${local['nombre_local']} (${local['tipo']}), ${local['origen']}',
            ),
            if ('${local['historia'] ?? ''}'.isNotEmpty)
              dato(Icons.notes_rounded, '${local['historia']}'),
          ],
          const SizedBox(height: 8),
          // Si no caben lado a lado, el botón baja.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Pastilla(
                  _roles[u['rol']] ?? '${u['rol']}',
                  fondo: estilo.color.withValues(alpha: 0.14),
                  letra: estilo.color,
                ),
                if (u['rol'] != 'admin')
                  BotonBorde(
                    compacto: true,
                    texto: activo ? 'Desactivar'.tr : 'Reactivar'.tr,
                    icono: activo
                        ? Icons.block_rounded
                        : Icons.check_circle_outline,
                    color: activo ? rojoAdmin(context) : colores.primary,
                    alPulsar: () => alCambiar(u),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VistaProductos extends StatelessWidget {
  const VistaProductos({
    super.key,
    required this.productos,
    required this.alCambiar,
    this.cabeza,
  });

  final List<Fila> productos;
  final ValueChanged<Fila> alCambiar;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) => _Lista(
    cabeza: cabeza,
    filas: productos,
    vacio: 'No hay productos'.tr,
    filtros: [
      ('Todos'.tr, (_) => true),
      ('Visibles'.tr, (p) => p['bloqueado'] != true && p['publicado'] == true),
      ('Ocultos'.tr, (p) => p['bloqueado'] == true),
    ],
    ordenes: [
      ('Más recientes'.tr, _masReciente),
      ('Por nombre'.tr, _porNombre),
      (
        'Por categoría'.tr,
        (a, b) =>
            _categoria(a['categoria']).compareTo(_categoria(b['categoria'])),
      ),
      (
        'Menos disponibles'.tr,
        (a, b) => (a['cantidad_disponible'] as num).compareTo(
          b['cantidad_disponible'] as num,
        ),
      ),
    ],
    tarjeta: (context, p) {
      final bloqueado = p['bloqueado'] == true;
      final retirado = !bloqueado && p['publicado'] != true;
      final colores = Theme.of(context).colorScheme;
      final categoria =
          Categoria.values.asNameMap()[p['categoria']] ?? Categoria.otros;
      return _Ficha(
        titulo: '${p['nombre']}',
        icono: IconoAlimento(iconoCategoria(categoria), color: colores.primary),
        etiquetas: [
          if (bloqueado)
            _pastillaRoja(context, 'Oculto por administración'.tr)
          else if (retirado)
            Pastilla.neutra(context, 'Retirado por el productor'.tr)
          else
            _pastillaVerde(context, 'Visible'.tr),
          Pastilla.neutra(context, _categoria(p['categoria'])),
        ],
        datos: [
          ('Productor'.tr, '${p['productor']}'),
          (
            'Precio'.tr,
            '{0} por {1}'.trCon([dolares(p['precio_centavos']), p['unidad']]),
          ),
          ('Disponible'.tr, 'quedan {0}'.trCon([p['cantidad_disponible']])),
          ('Publicado'.tr, fechaCorta(p['creado_en'])),
        ],
        boton: BotonBorde(
          texto: bloqueado ? 'Mostrar'.tr : 'Ocultar'.tr,
          icono: bloqueado
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: bloqueado ? colores.primary : rojoAdmin(context),
          alPulsar: () => alCambiar(p),
        ),
      );
    },
  );
}

/// Etiqueta con el color del estado de un pedido.
class PastillaEstado extends StatelessWidget {
  const PastillaEstado(this.estado, {super.key});

  final Object? estado;

  @override
  Widget build(BuildContext context) {
    final e = EstadoPedido.todos(context)[estado];
    if (e == null) return Pastilla.neutra(context, '$estado');
    return Pastilla(
      e.nombre,
      fondo: e.barra.withValues(alpha: 0.2),
      letra: e.texto,
    );
  }
}

class VistaPedidos extends StatelessWidget {
  const VistaPedidos({
    super.key,
    required this.pedidos,
    this.cabeza,
    this.filtroInicial = 0,
  });

  /// Posición del filtro "Enviados": los que esperan respuesta.
  static const filtroPorAtender = 1;

  final List<Fila> pedidos;
  final Widget? cabeza;
  final int filtroInicial;

  @override
  Widget build(BuildContext context) {
    final estados = EstadoPedido.todos(context);
    return _Lista(
      cabeza: cabeza,
      filas: pedidos,
      maxColumnas: 2,
      filtroInicial: filtroInicial,
      vacio: 'No hay pedidos'.tr,
      filtros: [
        ('Todos'.tr, (_) => true),
        for (final clave in const [
          'enviado',
          'confirmado',
          'rechazado',
          'entregado',
        ])
          (estados[clave]!.plural, (p) => p['estado'] == clave),
      ],
      estilos: [
        (
          icono: Icons.receipt_long_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        for (final clave in const [
          'enviado',
          'confirmado',
          'rechazado',
          'entregado',
        ])
          (icono: _iconoEstado(clave), color: estados[clave]!.texto),
      ],
      tarjeta: (context, p) => _FichaPedido(p, estados[p['estado']]),
    );
  }
}

IconData _iconoEstado(Object? estado) => switch (estado) {
  'enviado' => Icons.schedule_rounded,
  'confirmado' => Icons.thumb_up_alt_outlined,
  'rechazado' => Icons.close_rounded,
  'entregado' => Icons.check_circle_outline_rounded,
  _ => Icons.receipt_long_outlined,
};

/// Un pedido: qué es y cuánto cuesta arriba, quién con quién abajo.
class _FichaPedido extends StatelessWidget {
  const _FichaPedido(this.pedido, this.estado);

  final Fila pedido;
  final EstadoPedido? estado;

  @override
  Widget build(BuildContext context) {
    final p = pedido;
    final colores = Theme.of(context).colorScheme;
    final color = estado?.texto ?? colores.primary;
    Widget persona(IconData icono, String papel, Object? nombre) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icono, size: 16, color: colores.onSurfaceVariant),
          const SizedBox(width: 8),
          SizedBox(
            width: 86,
            child: Text(papel, maxLines: 1, style: letraTenue(context)),
          ),
          Expanded(
            child: Text('$nombre', style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
    return TarjetaAdmin(
      franja: color,
      relleno: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(_iconoEstado(p['estado']), size: 20, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p['producto']}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${p['cantidad']} × ${p['unidad']}',
                      style: letraTenue(context, 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                dolares(p['total_centavos']),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Divider(color: colores.outlineVariant),
          persona(
            Icons.shopping_basket_outlined,
            'Consumidor'.tr,
            p['comprador'],
          ),
          persona(Icons.agriculture_outlined, 'Productor'.tr, p['productor']),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PastillaEstado(p['estado']),
              Text(fechaCorta(p['creado_en']), style: letraTenue(context)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Lo que ha hecho la administración: tabla en la computadora y tarjetas en
/// el teléfono.
class VistaRegistro extends StatefulWidget {
  const VistaRegistro({
    super.key,
    required this.acciones,
    required this.busqueda,
    this.cabeza,
  });

  final List<Fila> acciones;
  final String busqueda;
  final Widget? cabeza;

  @override
  State<VistaRegistro> createState() => _VistaRegistroState();
}

class _VistaRegistroState extends State<VistaRegistro> {
  int? _dias;
  String? _modulo;

  static String _clave(Fila a) =>
      '${a['accion']}'.endsWith('_producto') ? 'productos' : 'usuarios';

  static String _nombreModulo(Fila a) =>
      _clave(a) == 'productos' ? 'Productos'.tr : 'Usuarios'.tr;

  static String _motivo(Fila a) =>
      '${a['motivo'] ?? ''}'.isEmpty ? '' : 'Motivo: {0}'.trCon([a['motivo']]);

  /// Copia lo que se ve como tabla (CSV), lista para pegar en una hoja.
  Future<void> _copiar(List<Fila> filas) async {
    String celda(Object? valor) {
      var texto = '${valor ?? ''}';
      // Que una hoja de cálculo no lo tome como fórmula.
      if (RegExp(r'^[=+\-@]').hasMatch(texto)) texto = "'$texto";
      return '"${texto.replaceAll('"', '""')}"';
    }

    final lineas = [
      [
        'Fecha y hora'.tr,
        'Módulo'.tr,
        'Usuario'.tr,
        'Acción realizada'.tr,
        'Motivo'.tr,
      ],
      for (final a in filas)
        [
          fechaConHora(a['creado_en']),
          _nombreModulo(a),
          a['admin'],
          '${nombreAccion(a['accion'])}: ${a['objetivo']}',
          a['motivo'],
        ],
    ];
    final capa = Overlay.of(context, rootOverlay: true);
    await Clipboard.setData(
      ClipboardData(text: lineas.map((l) => l.map(celda).join(',')).join('\n')),
    );
    if (!mounted) return;
    mostrarAvisoEn(
      capa,
      'Historial copiado. Pégalo en una hoja de cálculo.'.tr,
      tipo: TipoAviso.exito,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filas = [
      for (final a in widget.acciones)
        if (enLosUltimos(_dias, a['creado_en']) &&
            (_modulo == null || _clave(a) == _modulo) &&
            _coincide(widget.busqueda, [
              nombreAccion(a['accion']),
              a['objetivo'],
              a['admin'],
              a['motivo'],
              _nombreModulo(a),
            ]))
          a,
    ];
    return LayoutBuilder(
      builder: (context, medidas) {
        final tabla = medidas.maxWidth >= 760;
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            ?widget.cabeza,
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                Desplegable<int?>(
                  valor: _dias,
                  icono: Icons.calendar_today_outlined,
                  opciones: [
                    (null, 'Todo'.tr),
                    (1, 'Hoy'.tr),
                    (7, '{0} días'.trCon([7])),
                    (30, '{0} días'.trCon([30])),
                  ],
                  alElegir: (d) => setState(() => _dias = d),
                ),
                Desplegable<String?>(
                  valor: _modulo,
                  opciones: [
                    (null, 'Todos los módulos'.tr),
                    ('usuarios', 'Usuarios'.tr),
                    ('productos', 'Productos'.tr),
                  ],
                  alElegir: (m) => setState(() => _modulo = m),
                ),
                BotonBorde(
                  texto: 'Copiar historial'.tr,
                  icono: Icons.copy_rounded,
                  alPulsar: filas.isEmpty ? null : () => _copiar(filas),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (filas.isEmpty)
              _SinNada(
                widget.acciones.isEmpty
                    ? 'Todavía no hay acciones'.tr
                    : 'Nada coincide.'.tr,
              )
            else if (tabla)
              _tabla(context, filas)
            else
              for (final a in filas) _tarjeta(context, a),
          ],
        );
      },
    );
  }

  Widget _accion(BuildContext context, Fila a) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${nombreAccion(a['accion'])}: ${a['objetivo']}',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      if (_motivo(a).isNotEmpty) Text(_motivo(a), style: letraTenue(context)),
    ],
  );

  Widget _tarjeta(BuildContext context, Fila a) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TarjetaAdmin(
      relleno: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Pastilla.neutra(context, _nombreModulo(a)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  fechaConHora(a['creado_en']),
                  textAlign: TextAlign.end,
                  style: letraTenue(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _accion(context, a),
          const SizedBox(height: 2),
          Text('${a['admin']}', style: letraTenue(context)),
        ],
      ),
    ),
  );

  Widget _tabla(BuildContext context, List<Fila> filas) {
    final colores = Theme.of(context).colorScheme;
    Widget renglon(List<Widget> celdas) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          for (final (i, celda) in celdas.indexed)
            Expanded(
              flex: const [3, 2, 4, 7, 2][i],
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Align(alignment: Alignment.centerLeft, child: celda),
              ),
            ),
        ],
      ),
    );
    Widget texto(String t, {bool fuerte = false}) => Text(
      t,
      style: TextStyle(
        fontSize: 13,
        fontWeight: fuerte ? FontWeight.w600 : FontWeight.w400,
      ),
    );
    return TarjetaAdmin(
      relleno: EdgeInsets.zero,
      child: Column(
        children: [
          renglon([
            texto('Fecha y hora'.tr, fuerte: true),
            texto('Módulo'.tr, fuerte: true),
            texto('Usuario'.tr, fuerte: true),
            texto('Acción realizada'.tr, fuerte: true),
            texto('Estado'.tr, fuerte: true),
          ]),
          for (final a in filas) ...[
            Divider(height: 1, color: colores.outlineVariant),
            renglon([
              texto(fechaConHora(a['creado_en'])),
              texto(_nombreModulo(a)),
              texto('${a['admin']}'),
              _accion(context, a),
              // Solo se anota lo que sí se hizo: el servidor guarda el cambio
              // y su registro juntos, o ninguno.
              _pastillaVerde(context, 'Hecho'.tr),
            ]),
          ],
        ],
      ),
    );
  }
}

/// Buscador del Resumen: encuentra en usuarios, productos y pedidos, y lleva
/// a la sección con la búsqueda puesta.
class VistaBusqueda extends StatelessWidget {
  const VistaBusqueda({
    super.key,
    required this.datos,
    required this.busqueda,
    required this.alAbrir,
    this.cabeza,
  });

  final DatosAdmin datos;
  final String busqueda;
  final ValueChanged<int> alAbrir;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) {
    final grupos = [
      (
        1,
        'Usuarios'.tr,
        [
          for (final u in datos.usuarios)
            if (usuarioCoincide(u, busqueda))
              ('${u['nombre']}', '${u['correo']}'),
        ],
      ),
      (
        2,
        'Productos'.tr,
        [
          for (final p in datos.productos)
            if (productoCoincide(p, busqueda))
              ('${p['nombre']}', '${p['productor']}'),
        ],
      ),
      (
        3,
        'Pedidos'.tr,
        [
          for (final p in datos.pedidos)
            if (pedidoCoincide(p, busqueda))
              (
                '${p['producto']}',
                '${p['comprador']} · ${fechaCorta(p['creado_en'])}',
              ),
        ],
      ),
    ].where((g) => g.$3.isNotEmpty);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ?cabeza,
        if (grupos.isEmpty) _SinNada('Nada coincide.'.tr),
        for (final (seccion, titulo, filas) in grupos)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: TarjetaAdmin(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$titulo (${filas.length})',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  for (final (nombre, detalle) in filas.take(4))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text.rich(
                        TextSpan(
                          text: '$nombre  ',
                          style: const TextStyle(fontSize: 14),
                          children: [
                            TextSpan(text: detalle, style: letraTenue(context)),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  BotonBorde(
                    texto: 'Ver en {0}'.trCon([titulo]),
                    icono: Icons.arrow_forward_rounded,
                    alPulsar: () => alAbrir(seccion),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
