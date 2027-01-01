import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../data/servicio_cuentas.dart';
import '../data/api_admin.dart';
import '../data/api_simulada.dart';
import '../l10n/traductor.dart';
import '../widgets/admin/notificaciones_admin.dart';
import '../widgets/admin/datos_admin.dart';
import '../widgets/admin/menu_admin.dart';
import '../widgets/admin/metricas_admin.dart';
import '../widgets/admin/piezas_admin.dart';
import '../widgets/admin/revision_admin.dart';
import '../widgets/admin/vista_ia.dart';
import '../widgets/admin/vista_productores.dart';
import '../widgets/admin/vista_reportes.dart';
import '../widgets/admin/vista_revisiones.dart';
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
  static const _productores = 2;
  static const _revisiones = 4;
  static const _reportes = 5;
  static const _ia = 6;

  late final ApiAdmin _api = widget.api ?? ApiAdmin.segunLaApp();
  final _buscador = TextEditingController();

  int _seccion = _resumen;

  /// Null hasta que llega la primera respuesta.
  DatosAdmin? _datos;

  int _diasResumen = Metricas.dias;

  /// Período de los reportes; null toma todas las fechas.
  int? _diasReportes;

  /// Verdadero al llegar buscando pedidos sin respuesta: el perfil se abre en
  /// sus pedidos.
  bool _porPedidos = false;
  int _pestana = 0;

  int _apartado = VistaRevisiones.imagenes;

  /// El productor cuyo perfil está abierto, o null en la lista.
  String? _productor;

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

  void _irA(int seccion, {bool conBusqueda = false}) {
    if (!conBusqueda) _buscador.clear();
    setState(() {
      _seccion = seccion;
      _productor = null;
      _porPedidos = false;
    });
  }

  void _verPendientes() {
    _irA(_productores);
    _porPedidos = true;
  }

  List<Fila> _pendientes(DatosAdmin datos) => [
    for (final u in datos.usuarios)
      if ((u['reparto'] as Map?)?['revision'] == 'pendiente') u,
  ];

  void _verRevisiones(int apartado) {
    setState(() => _apartado = apartado);
    _irA(_revisiones);
  }

  void _verNotificaciones() {
    final datos = _datos;
    if (datos == null) return;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black26,
      builder: (hoja) {
        void cerrarY(VoidCallback ir) {
          Navigator.of(hoja).pop();
          ir();
        }

        return SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 72, 12, 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 380,
                  maxHeight: 480,
                ),
                child: Material(
                  elevation: 8,
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: PanelNotificaciones(
                    alertas: datos.alertas,
                    repartidores: _pendientes(datos),
                    porAtender: datos.porAtender,
                    alVerImagenes: () =>
                        cerrarY(() => _verRevisiones(VistaRevisiones.imagenes)),
                    alVerRepartidores: () => cerrarY(
                      () => _verRevisiones(VistaRevisiones.deRepartidores),
                    ),
                    alVerPedidos: () => cerrarY(_verPendientes),
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
        nota: d == null || d.porRevisar == 0
            ? null
            : '{0} por revisar'.trCon([d.porRevisar]),
      ),
      (
        titulo: 'Productores'.tr,
        detalle: 'Perfil de cada productor y lo que vende'.tr,
        icono: Icons.storefront_outlined,
        cuantos: d?.usuarios.where((u) => u['rol'] == 'productor').length,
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
      (
        titulo: 'Revisiones'.tr,
        detalle: 'Fotos y repartidores que esperan tu aprobación'.tr,
        icono: Icons.fact_check_outlined,
        cuantos: d == null ? null : d.alertas.length + d.porRevisar,
        nota: null,
      ),
      (
        titulo: 'Reportes'.tr,
        detalle: 'Ventas, pedidos y productos más pedidos'.tr,
        icono: Icons.assessment_outlined,
        cuantos: null,
        nota: null,
      ),
      (
        titulo: 'IA Surca'.tr,
        detalle: 'Demanda estimada y revisión automática de fotos'.tr,
        icono: Icons.auto_awesome_outlined,
        cuantos: null,
        nota: null,
      ),
    ];
  }

  String get _pista => switch (_seccion) {
    0 => 'Buscar usuarios, productos o pedidos'.tr,
    1 => 'Buscar por nombre, correo, rol o local'.tr,
    2 => 'Buscar por productor, local o producto'.tr,
    3 => 'Buscar por acción, usuario o motivo'.tr,
    4 => 'Buscar por nombre o producto'.tr,
    6 => 'Buscar por producto o productor'.tr,
    _ => 'Buscar por productor, producto o comprador'.tr,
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

  bool get _esSuper =>
      ServicioCuentas.instancia.usuarioActual?.rol == Rol.superadmin;

  Future<void> _cambiarRol(Fila cuenta) async {
    final rol = await showDialog<Rol>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Cambiar rol de {0}'.trCon([cuenta['nombre']])),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Tendrá que volver a iniciar sesión.'.tr),
          ),
          for (final r in Rol.values)
            if (r != Rol.superadmin && r.name != cuenta['rol'])
              SimpleDialogOption(
                key: Key('rol_nuevo_${r.name}'),
                onPressed: () => Navigator.of(context).pop(r),
                child: Text(r.etiqueta),
              ),
        ],
      ),
    );
    if (rol == null || !mounted) return;
    // Un rol cambia lo que la persona puede hacer: se pregunta antes.
    final seguro = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.manage_accounts_outlined),
        title: Text('¿Seguro que quieres dar este rol?'.tr),
        content: Text(
          '{0} pasará a ser {1}.'.trCon([cuenta['nombre'], rol.etiqueta]),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancelar'.tr),
          ),
          FilledButton(
            key: const Key('confirmar_rol'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Sí, dar el rol'.tr),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;
    await _cambiar(
      titulo: '',
      pideMotivo: false,
      accion: (_) => _api.cambiarRol(cuenta['id'] as String, rol.name),
    );
  }

  Future<void> _revisarRepartidor(Fila cuenta) async {
    final datos = <String, dynamic>{
      ...cuenta,
      ...(cuenta['reparto'] as Map).cast<String, dynamic>(),
    };
    final decision = await showDialog<Decision>(
      context: context,
      builder: (_) => DialogoRevision(api: _api, datos: datos),
    );
    if (decision == null || !mounted) return;
    await _cambiar(
      titulo: '',
      pideMotivo: false,
      accion: (_) => _api.revisarRepartidor(
        cuenta['id'] as String,
        decision.aprobado,
        decision.motivo,
      ),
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
    _reportes => Desplegable<int?>(
      key: const Key('periodo_admin'),
      valor: _diasReportes,
      icono: Icons.calendar_today_outlined,
      opciones: [
        (null, 'Todo'.tr),
        for (final d in const [7, 30]) (d, '{0} días'.trCon([d])),
      ],
      alElegir: (d) => setState(() => _diasReportes = d),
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
          alRevisar: _revisarRepartidor,
          alCambiarRol: _esSuper ? _cambiarRol : null,
          cabeza: cabeza,
        );
      case _productores:
        return _vistaProductores(datos, busqueda, cabeza);
      case _ia:
        final buscado = busqueda.trim().toLowerCase();
        return VistaIa(
          estimaciones: [
            for (final e in datos.estimaciones)
              if ('${e['producto']} ${e['productor']}'.toLowerCase().contains(
                buscado,
              ))
                e,
          ],
          fotosPorRevisar: datos.alertas.length,
          masPedidos: (datos.resumen['mas_pedidos'] as List? ?? const [])
              .cast<Fila>(),
          sinEstimacion: datos.productos
              .where(
                (p) =>
                    p['publicado'] == true &&
                    p['bloqueado'] != true &&
                    !datos.estimaciones.any((e) => e['producto_id'] == p['id']),
              )
              .length,
          alVerFotos: () => _verRevisiones(VistaRevisiones.imagenes),
          cabeza: cabeza,
        );
      case _reportes:
        return VistaReportes(
          usuarios: [
            for (final u in datos.usuarios)
              if (u['rol'] != 'productor' || usuarioCoincide(u, busqueda)) u,
          ],
          pedidos: [
            for (final p in datos.pedidos)
              if (enLosUltimos(_diasReportes, p['creado_en']) &&
                  pedidoCoincide(p, busqueda))
                p,
          ],
          cabeza: cabeza,
        );
      case _revisiones:
        final texto = busqueda.trim().toLowerCase();
        return VistaRevisiones(
          api: _api,
          alertas: texto.isEmpty
              ? datos.alertas
              : [
                  for (final a in datos.alertas)
                    if ('${a['producto']} ${a['productor']}'
                        .toLowerCase()
                        .contains(texto))
                      a,
                ],
          repartidores: [
            for (final u in _pendientes(datos))
              if (usuarioCoincide(u, busqueda)) u,
          ],
          apartado: _apartado,
          alElegirApartado: (i) => setState(() => _apartado = i),
          alCambiar: _actualizar,
          alRevisar: _revisarRepartidor,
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

  int _sinRespuesta(DatosAdmin datos, Fila u) => datos.pedidos
      .where((p) => p['productor_id'] == u['id'] && p['estado'] == 'enviado')
      .length;

  /// La lista de productores, o el perfil del que se haya abierto.
  Widget _vistaProductores(DatosAdmin datos, String busqueda, Widget? cabeza) {
    final productores = [
      for (final u in datos.usuarios)
        if (u['rol'] == 'productor') u,
    ];
    final abierto = productores.where((u) => u['id'] == _productor).firstOrNull;
    if (abierto != null) {
      return PerfilProductor(
        productor: abierto,
        productos: [
          for (final p in datos.productos)
            if (p['productor_id'] == abierto['id'] &&
                productoCoincide(p, busqueda))
              p,
        ],
        alVolver: () {
          _buscador.clear();
          setState(() => _productor = null);
        },
        pedidos: [
          for (final p in datos.pedidos)
            if (p['productor_id'] == abierto['id'] &&
                pedidoCoincide(p, busqueda))
              p,
        ],
        pestana: _pestana,
        alElegirPestana: (i) => setState(() => _pestana = i),
        alCambiarCuenta: _cambiarCuenta,
        alCambiarProducto: _cambiarProducto,
        cabeza: cabeza,
      );
    }
    return VistaProductores(
      productores: [
        for (final u in productores)
          if (usuarioCoincide(u, busqueda) ||
              datos.productos.any(
                (p) =>
                    p['productor_id'] == u['id'] &&
                    productoCoincide(p, busqueda),
              ) ||
              datos.pedidos.any(
                (p) =>
                    p['productor_id'] == u['id'] && pedidoCoincide(p, busqueda),
              ))
            u,
      ]..sort((a, b) => _sinRespuesta(datos, b) - _sinRespuesta(datos, a)),
      productos: datos.productos,
      pedidos: datos.pedidos,
      alAbrir: (u) {
        _buscador.clear();
        setState(() {
          _productor = u['id'] as String;
          _pestana = _porPedidos && _sinRespuesta(datos, u) > 0 ? 1 : 0;
        });
      },
      cabeza: cabeza,
    );
  }

  /// Barra de arriba. En la computadora incluye buscador y período.
  Widget _barra(bool amplio) {
    final colores = Theme.of(context).colorScheme;
    final s = _secciones[_seccion];
    final periodo = amplio ? _periodo() : null;
    return Container(
      height: amplio ? 100 : 72,
      padding: EdgeInsets.only(left: amplio ? 24 : 16, right: amplio ? 16 : 6),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: colores.outlineVariant)),
      ),
      child: Row(
        children: [
          // En la computadora manda el buscador; la sección ya se ve marcada
          // en el menú. En el teléfono queda el nombre de la sección.
          if (amplio) ...[
            SizedBox(
              width: (MediaQuery.sizeOf(context).width * 0.28).clamp(240, 440),
              child: BuscadorAdmin(controlador: _buscador, pista: _pista),
            ),
            if (periodo != null) ...[const SizedBox(width: 10), periodo],
            const SizedBox(width: 16),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: amplio
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (!amplio)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(s.titulo, style: letraTitulo(context, 20)),
                  ),
                if (_api.simulada)
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AvisoSimulado(),
                  ),
              ],
            ),
          ),
          if (amplio) ...[
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Actualizar'.tr,
              onPressed: _actualizar,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
          CampanaAdmin(
            cuantas:
                (_datos?.alertas.length ?? 0) +
                (_datos?.porRevisar ?? 0) +
                (_datos?.porAtender ?? 0),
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
      canPop: _seccion == _resumen && _productor == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Del perfil se vuelve a la lista de productores.
        if (_productor != null) {
          setState(() => _productor = null);
        } else {
          _irA(_resumen);
        }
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
