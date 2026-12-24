import 'package:flutter/material.dart';

import '../data/api_admin.dart';
import '../data/api_simulada.dart';
import '../l10n/traductor.dart';
import '../widgets/admin/notificaciones_admin.dart';
import '../widgets/admin/datos_admin.dart';
import '../widgets/admin/menu_admin.dart';
import '../widgets/admin/metricas_admin.dart';
import '../widgets/admin/piezas_admin.dart';
import '../widgets/admin/vistas_admin.dart';
import '../widgets/aviso_flotante.dart';
import '../widgets/carga_datos.dart';
import '../widgets/catalogo/riel_catalogo.dart';

/// Panel del administrador. En la computadora: menú a la izquierda y barra con
/// buscador arriba. En el teléfono: secciones abajo y el buscador en la lista.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, this.api});

  static const ruta = '/admin';

  /// Permite pasar otra API en las pruebas.
  final ApiAdmin? api;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  static const _resumen = 0;
  static const _pedidos = 3;

  late final ApiAdmin _api = widget.api ?? ApiAdmin.segunLaApp();
  final _buscador = TextEditingController();

  int _seccion = _resumen;

  /// Null hasta que llega la primera respuesta.
  DatosAdmin? _datos;

  int _diasResumen = Metricas.dias;

  /// Null muestra los pedidos de todas las fechas.
  int? _diasPedidos;

  /// Con qué filtro se abre Pedidos. La campana entra directo a los pendientes.
  int _filtroPedidos = 0;
  int _entradasAPedidos = 0;

  @override
  void initState() {
    super.initState();
    _buscador.addListener(_alBuscar);
  }

  void _alBuscar() => setState(() {});

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  Future<DatosAdmin> _pedir() async {
    final datos = await DatosAdmin.pedir(_api);
    if (mounted) setState(() => _datos = datos);
    return datos;
  }

  /// Vuelve a pedir todo sin borrar lo que ya se ve.
  Future<void> _actualizar() async {
    final capa = Overlay.of(context, rootOverlay: true);
    try {
      await _pedir();
    } on ApiException catch (e) {
      if (mounted) mostrarAvisoEn(capa, e.mensaje, tipo: TipoAviso.error);
    }
  }

  void _irA(int seccion, {bool conBusqueda = false, int filtroPedidos = 0}) {
    if (!conBusqueda) _buscador.clear();
    setState(() {
      _seccion = seccion;
      _filtroPedidos = filtroPedidos;
      _entradasAPedidos++;
      // Que ningún período esconda lo que se vino a buscar.
      if (seccion == _pedidos) _diasPedidos = null;
    });
  }

  void _verPendientes() =>
      _irA(_pedidos, filtroPedidos: VistaPedidos.filtroPorAtender);

  void _verNotificaciones() {
    final datos = _datos;
    if (datos == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (hoja) => PanelNotificaciones(
        api: _api,
        alertas: datos.alertas,
        porAtender: datos.porAtender,
        alVerPedidos: () {
          Navigator.of(hoja).pop();
          _verPendientes();
        },
        alCambiar: _actualizar,
      ),
    );
  }

  List<SeccionAdmin> get _secciones {
    final d = _datos;
    return [
      (
        titulo: 'Resumen'.tr,
        detalle: 'Panel general de control, ventas y actividad de Loja'.tr,
        icono: Icons.dashboard_outlined,
        cuantos: null,
        nota: null,
      ),
      (
        titulo: 'Usuarios'.tr,
        detalle: 'Productores, compradores y cuentas registradas'.tr,
        icono: Icons.people_outline_rounded,
        cuantos: d?.usuarios.length,
        nota: null,
      ),
      (
        titulo: 'Productos'.tr,
        detalle: 'Catálogo de productos, precios y disponibilidad'.tr,
        icono: Icons.storefront_outlined,
        cuantos: d?.productos.length,
        nota: null,
      ),
      (
        titulo: 'Pedidos'.tr,
        detalle: 'Historial, seguimiento y estados de los pedidos'.tr,
        icono: Icons.receipt_long_outlined,
        cuantos: d?.pedidos.length,
        nota: d == null || d.porAtender == 0
            ? null
            : '{0} por atender'.trCon([d.porAtender]),
      ),
      (
        titulo: 'Registro'.tr,
        detalle: 'Historial de acciones de la administración'.tr,
        icono: Icons.history_rounded,
        cuantos: null,
        nota: null,
      ),
    ];
  }

  String get _pista => switch (_seccion) {
    0 => 'Buscar usuarios, productos o pedidos'.tr,
    1 => 'Buscar por nombre, correo, rol o local'.tr,
    2 => 'Buscar por nombre, categoría o productor'.tr,
    3 => 'Buscar por producto, comprador o productor'.tr,
    _ => 'Buscar por acción, usuario o motivo'.tr,
  };

  /// Pide el motivo si hace falta, hace el cambio y avisa.
  Future<void> _cambiar({
    required String titulo,
    required bool pideMotivo,
    required Future<void> Function(String motivo) accion,
  }) async {
    final motivo = pideMotivo
        ? await showDialog<String>(
            context: context,
            builder: (_) => _DialogoMotivo(titulo: titulo),
          )
        : '';
    if (motivo == null || !mounted) return;
    final capa = Overlay.of(context, rootOverlay: true);
    String mensaje = 'Listo'.tr;
    var tipo = TipoAviso.exito;
    try {
      await accion(motivo);
    } on ApiException catch (e) {
      mensaje = e.mensaje;
      tipo = TipoAviso.error;
    }
    if (!mounted) return;
    mostrarAvisoEn(capa, mensaje, tipo: tipo);
    await _actualizar();
  }

  void _cambiarCuenta(Fila cuenta) {
    final activo = cuenta['activo'] == true;
    _cambiar(
      titulo: 'Desactivar a {0}'.trCon([cuenta['nombre']]),
      pideMotivo: activo,
      accion: (motivo) =>
          _api.cambiarCuenta(cuenta['id'] as String, !activo, motivo),
    );
  }

  void _cambiarProducto(Fila producto) {
    final bloqueado = producto['bloqueado'] == true;
    _cambiar(
      titulo: 'Ocultar {0}'.trCon([producto['nombre']]),
      pideMotivo: !bloqueado,
      accion: (motivo) =>
          _api.bloquearProducto(producto['id'] as String, !bloqueado, motivo),
    );
  }

  /// El período, solo en las secciones que lo usan.
  Widget? _periodo() => switch (_seccion) {
    _resumen => Desplegable<int>(
      key: const Key('periodo_admin'),
      valor: _diasResumen,
      icono: Icons.calendar_today_outlined,
      opciones: [
        for (final d in const [7, 14, 30]) (d, '{0} días'.trCon([d])),
      ],
      alElegir: (d) => setState(() => _diasResumen = d),
    ),
    _pedidos => Desplegable<int?>(
      key: const Key('periodo_admin'),
      valor: _diasPedidos,
      icono: Icons.calendar_today_outlined,
      opciones: [
        (null, 'Todo'.tr),
        for (final d in const [7, 30]) (d, '{0} días'.trCon([d])),
      ],
      alElegir: (d) => setState(() => _diasPedidos = d),
    ),
    _ => null,
  };

  Widget _vista(DatosAdmin datos, Widget? cabeza) {
    final busqueda = _buscador.text;
    switch (_seccion) {
      case 0:
        if (busqueda.trim().isNotEmpty) {
          return VistaBusqueda(
            datos: datos,
            busqueda: busqueda,
            cabeza: cabeza,
            alAbrir: (seccion) => _irA(seccion, conBusqueda: true),
          );
        }
        return VistaResumen(
          datos: datos,
          dias: _diasResumen,
          alVerPendientes: _verPendientes,
          cabeza: cabeza,
        );
      case 1:
        return VistaUsuarios(
          usuarios: [
            for (final u in datos.usuarios)
              if (usuarioCoincide(u, busqueda)) u,
          ],
          alCambiar: _cambiarCuenta,
          cabeza: cabeza,
        );
      case 2:
        return VistaProductos(
          productos: [
            for (final p in datos.productos)
              if (productoCoincide(p, busqueda)) p,
          ],
          alCambiar: _cambiarProducto,
          cabeza: cabeza,
        );
      case _pedidos:
        return VistaPedidos(
          key: ValueKey(_entradasAPedidos),
          filtroInicial: _filtroPedidos,
          pedidos: [
            for (final p in datos.pedidos)
              if (enLosUltimos(_diasPedidos, p['creado_en']) &&
                  pedidoCoincide(p, busqueda))
                p,
          ],
          cabeza: cabeza,
        );
      default:
        return VistaRegistro(
          acciones: datos.acciones,
          busqueda: busqueda,
          cabeza: cabeza,
        );
    }
  }

  /// Barra de arriba. En la computadora incluye buscador y período.
  Widget _barra(bool amplio) {
    final colores = Theme.of(context).colorScheme;
    final s = _secciones[_seccion];
    final periodo = amplio ? _periodo() : null;
    return Container(
      height: amplio ? 104 : 72,
      padding: EdgeInsets.only(left: amplio ? 24 : 16, right: amplio ? 16 : 6),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: colores.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    // En el teléfono no entra el título completo.
                    amplio
                        ? 'Administración · {0}'.trCon([s.titulo])
                        : s.titulo,
                    style: letraTitulo(context, amplio ? 24 : 20),
                  ),
                ),
                if (amplio)
                  Text(
                    s.detalle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: letraTenue(context, 13),
                  ),
                if (_api.simulada) const AvisoSimulado(),
              ],
            ),
          ),
          if (amplio) ...[
            const SizedBox(width: 16),
            SizedBox(
              width: (MediaQuery.sizeOf(context).width * 0.24).clamp(220, 380),
              child: BuscadorAdmin(controlador: _buscador, pista: _pista),
            ),
            if (periodo != null) ...[const SizedBox(width: 10), periodo],
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Actualizar'.tr,
              onPressed: _actualizar,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
          CampanaAdmin(
            cuantas: (_datos?.alertas.length ?? 0) + (_datos?.porAtender ?? 0),
            alPulsar: _verNotificaciones,
          ),
          const PerfilAdmin(),
        ],
      ),
    );
  }

  /// Buscador y período del teléfono: van dentro de la lista y se desplazan
  /// con ella.
  Widget _cabezaTelefono() {
    final periodo = _periodo();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: BuscadorAdmin(controlador: _buscador, pista: 'Buscar'.tr),
          ),
          if (periodo != null) ...[const SizedBox(width: 8), periodo],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lateral = MediaQuery.sizeOf(context).width >= 600;
    final amplio = RielCatalogo.deComputadora(context);
    final secciones = _secciones;
    final datos = _datos;
    final contenido = Column(
      children: [
        _barra(amplio),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: datos == null
                  ? CargaDatos<DatosAdmin>(
                      cargar: _pedir,
                      estaVacio: (_) => false,
                      textoCarga: 'Cargando el resumen…'.tr,
                      tituloVacio: '',
                      textoVacio: '',
                      conDatos: (_, _) => const SizedBox.shrink(),
                    )
                  // Deslizar hacia abajo vuelve a pedir la información.
                  : RefreshIndicator(
                      onRefresh: _actualizar,
                      child: _vista(datos, amplio ? null : _cabezaTelefono()),
                    ),
            ),
          ),
        ),
      ],
    );
    final pantalla = Scaffold(
      // El fondo de la barra sigue hasta el borde de arriba del teléfono.
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      body: SafeArea(
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: lateral
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MenuAdmin(
                      secciones: secciones,
                      actual: _seccion,
                      alElegir: _irA,
                      compacto: !amplio,
                    ),
                    Expanded(child: contenido),
                  ],
                )
              : contenido,
        ),
      ),
      bottomNavigationBar: lateral
          ? null
          : NavigationBarTheme(
              data: NavigationBarTheme.of(context).copyWith(
                labelTextStyle: const WidgetStatePropertyAll(
                  TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              child: NavigationBar(
                height: 68,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerLow,
                selectedIndex: _seccion,
                onDestinationSelected: _irA,
                destinations: [
                  for (final s in secciones)
                    NavigationDestination(icon: Icon(s.icono), label: s.titulo),
                ],
              ),
            ),
    );
    return PopScope(
      // El gesto atrás desde otra sección regresa primero al resumen.
      canPop: _seccion == _resumen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _irA(_resumen);
      },
      child: pantalla,
    );
  }
}

/// Quitar algo a alguien exige decir por qué.
class _DialogoMotivo extends StatefulWidget {
  const _DialogoMotivo({required this.titulo});

  final String titulo;

  @override
  State<_DialogoMotivo> createState() => _DialogoMotivoState();
}

class _DialogoMotivoState extends State<_DialogoMotivo> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titulo),
    content: TextField(
      key: const Key('campo_motivo'),
      controller: _texto,
      autofocus: true,
      maxLength: 200,
      decoration: InputDecoration(labelText: 'Motivo'.tr),
      onChanged: (_) => setState(() {}),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text('Cancelar'.tr),
      ),
      FilledButton(
        onPressed: _texto.text.trim().length < 3
            ? null
            : () => Navigator.of(context).pop(_texto.text.trim()),
        child: Text('Confirmar'.tr),
      ),
    ],
  );
}
