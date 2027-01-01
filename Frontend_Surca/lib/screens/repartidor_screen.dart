import 'package:flutter/material.dart';

import '../data/nube/nube.dart';
import '../widgets/barra_liquida.dart';
import '../widgets/aviso_flotante.dart';

import '../data/carrito.dart';
import '../data/compartir/compartidor.dart';
import '../data/disponibilidad.dart';
import '../data/entrega_ejemplo.dart';
import '../theme/control_tema.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/repartidor/colores_reparto.dart';
import '../widgets/repartidor/estrellas.dart';
import '../data/api_simulada.dart';
import '../data/cantones_ecuador.dart';
import '../data/reparto_en_nube.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/repartidor/fichas_entrega.dart';
import '../widgets/repartidor/logo_whatsapp.dart';
import '../widgets/repartidor/mapa_real.dart';
import '../widgets/repartidor/panel_amplio.dart';
import '../widgets/repartidor/pedidos_disponibles.dart';
import '../widgets/repartidor/perfil_repartidor.dart';
import '../widgets/repartidor/perfil_telefono.dart';
import '../widgets/repartidor/revision_repartidor.dart';
import 'cobro_entrega_screen.dart';
import '../l10n/traductor.dart';
import '../data/entregas.dart';
import '../data/almacen_pagos.dart';

/// Vista del repartidor con el pedido que lleva en este momento. Es una vista
/// de prueba con datos simulados: el reparto aún no existe en la API.
class RepartidorScreen extends StatefulWidget {
  const RepartidorScreen({
    super.key,
    this.entrega = entregaEjemplo,
    this.nombre,
  });

  static const ruta = '/repartidor';

  final EntregaSimulada entrega;

  /// Quien se acaba de registrar. Sin él se muestra el repartidor de ejemplo.
  final String? nombre;

  @override
  State<RepartidorScreen> createState() => _RepartidorScreenState();
}

class _RepartidorScreenState extends State<RepartidorScreen> {
  /// 0 Pedidos, 1 Entregas, 2 Ganancias, 3 Historial, 4 Perfil.
  int _pestana = 0;
  bool _entregado = false;

  String get _cuenta => widget.nombre ?? repartidorEjemplo.nombre;

  /// Inactivo no ve ni toma pedidos. La entrega que ya lleva la puede terminar.
  bool get _enLinea => AlmacenDisponibilidad.de(_cuenta);

  Future<void> _cambiarLinea(bool disponible) async {
    try {
      await guardarDisponibilidad(_cuenta, disponible);
      await _cargarRepartos();
    } on ApiException catch (e) {
      if (mounted) mostrarError(context, e.mensaje);
    }
  }

  /// La entrega que se tomó.
  EntregaSimulada? _actual;
  late final _disponibles = [widget.entrega, ...pedidosExtraEjemplo];
  final _descartados = <EntregaSimulada>[];
  final _hoy = [...entregasHoyEjemplo];

  bool get _ocupado => _actual != null && !_entregado;

  /// El servidor de entregas; null deja la vista de ejemplo.
  NubeConEntregas? _nube;
  Repartos? _repartos;
  final _ocultos = <String>{};
  bool _enviando = false;

  /// Verdadero cuando los pedidos son los de la base.
  bool get _real => _repartos != null;

  static EntregaSimulada _aEntrega(Viaje v) => EntregaSimulada(
    pedidoId: v.id,
    numero: v.id.substring(0, 4).toUpperCase(),
    finca: v.origen.isEmpty ? v.finca : '${v.finca} · ${v.origen}',
    destino: '${v.direccion}, ${v.canton}',
    cliente: v.cliente,
    productos: v.productos,
    notas: '',
    distancia: '',
    minutos: 0,
    envioCentavos: costoEnvioSimuladoCentavos,
    ruta: const [],
    pago: v.pago == 'transferencia'
        ? FormaDePago.transferencia
        : FormaDePago.alRecibir,
    telefono: v.telefono,
    canton: v.canton,
  );

  Future<void> _cargarRepartos() async {
    final nube = _nube;
    if (nube == null) return;
    try {
      final repartos = await nube.leerRepartos();
      if (!mounted) return;
      setState(() {
        _repartos = repartos;
        if (repartos == null) return;
        final actual = repartos.actual;
        // La recién entregada se sigue viendo hasta tomar otra.
        if (actual != null) {
          _actual = _aEntrega(actual);
          _entregado = false;
        } else if (!_entregado) {
          _actual = null;
        }
        _hoy
          ..clear()
          ..addAll([
            for (final v in repartos.hechas.reversed)
              (
                numero: v.id.substring(0, 4).toUpperCase(),
                finca: v.finca,
                destino: '${v.direccion}, ${v.canton}',
                envioCentavos: costoEnvioSimuladoCentavos,
                hora: _hora((v.entregadoEn ?? DateTime.now()).toLocal()),
                km: 0.0,
                productos: v.productos.map((p) => p.texto).join(' • '),
              ),
          ]);
      });
    } on ApiException catch (e) {
      if (mounted) mostrarError(context, e.mensaje);
    }
  }

  /// Toma o entrega en el servidor y vuelve a leer. Verdadero si salió bien.
  Future<bool> _enServidor(Future<void> Function() accion) async {
    if (_enviando) return false;
    _enviando = true;
    var bien = true;
    try {
      await accion();
    } on ApiException catch (e) {
      bien = false;
      if (mounted) mostrarError(context, e.mensaje);
    }
    _enviando = false;
    await _cargarRepartos();
    return bien;
  }

  void _elegirPestana(int i) {
    setState(() => _pestana = i);
    _cargarRepartos();
  }

  String get _calificacion {
    if (widget.nombre == null) return repartidorEjemplo.calificacion;
    final estrellas = _repartos?.estrellas;
    // Quien recién empieza todavía no tiene calificación.
    return estrellas == null
        ? 'Nuevo'.tr
        : estrellas.toStringAsFixed(1).replaceAll('.', ',');
  }

  /// El cantón donde reparte, o null si todavía no lo eligió.
  String? get _canton {
    final guardado = AlmacenRepartidor.de(_cuenta).sector;
    return leerUbicacion(guardado) == null ? null : guardado;
  }

  /// Solo ve los pedidos de su cantón.
  List<EntregaSimulada> get _porTomar => _real
      // El servidor ya manda solo los del cantón.
      ? [
          for (final v in _repartos!.disponibles)
            if (!_ocultos.contains(v.id)) _aEntrega(v),
        ]
      : [
          for (final pedido in _disponibles)
            if (_canton == null || pedido.canton == _canton) pedido,
        ];

  @override
  void initState() {
    super.initState();
    final cuenta = widget.nombre;
    if (cuenta != null) _cargarFicha(cuenta);
    if (cuenta != null) {
      _nube = entregasDe(cuenta);
      _cargarRepartos();
    }
    if (cuenta != null && conRevision(cuenta)) {
      _revisando = true;
      _cargarRevision();
    }
  }

  /// Mientras el administrador no apruebe no se ve el panel.
  RevisionRepartidor? _revision;
  bool _revisando = false;
  String? _errorRevision;

  Future<void> _cargarRevision() async {
    try {
      final revision = await cargarRevision(widget.nombre!);
      if (!mounted) return;
      setState(() {
        _revision = revision;
        _revisando = false;
        _errorRevision = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorRevision = e.mensaje);
    }
  }

  /// Lo que la persona ya tenía guardado en la base.
  Future<void> _cargarFicha(String cuenta) async {
    try {
      await cargarFicha(cuenta);
    } on ApiException catch (e) {
      if (mounted) mostrarError(context, e.mensaje);
    }
  }

  Future<void> _tomar(EntregaSimulada pedido) async {
    if (_ocupado) return;
    if (!_enLinea) {
      mostrarAvisoFlotante(
        context,
        'Estás inactivo. Actívate para aceptar pedidos.'.tr,
        tipo: TipoAviso.info,
      );
      return;
    }
    if (pedido.pedidoId != null) {
      _entregado = false;
      if (await _enServidor(() => _nube!.tomarReparto(pedido.pedidoId!)) &&
          mounted) {
        setState(() => _pestana = 1);
        mostrarAvisoFlotante(
          context,
          'Tomaste el pedido #{0}'.trCon([pedido.numero]),
        );
      }
      return;
    }
    setState(() {
      _actual = pedido;
      _entregado = false;
      _disponibles.remove(pedido);
      _pestana = 1;
    });
    mostrarAvisoFlotante(
      context,
      'Tomaste el pedido #{0} (simulado)'.trCon([pedido.numero]),
    );
  }

  void _descartar(EntregaSimulada pedido) => setState(() {
    if (pedido.pedidoId != null) {
      _ocultos.add(pedido.pedidoId!);
      return;
    }
    _disponibles.remove(pedido);
    _descartados.add(pedido);
  });

  void _restaurar() => setState(() {
    _ocultos.clear();
    _disponibles.addAll(_descartados);
    _descartados.clear();
  });

  Future<void> _confirmarLlegada() async {
    final registrado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CobroEntregaScreen(entrega: _actual!)),
    );
    if (registrado != true || !mounted) return;
    final hecha = _actual!;
    final id = hecha.pedidoId;
    if (id != null) {
      setState(() => _entregado = true);
      if (!await _enServidor(() => _nube!.entregarReparto(id))) {
        if (mounted) setState(() => _entregado = false);
        await _cargarRepartos();
      } else if (mounted) {
        mostrarAvisoFlotante(context, 'Entrega completada'.tr);
      }
      return;
    }
    setState(() {
      _entregado = true;
      _hoy.insert(0, (
        numero: hecha.numero,
        finca: hecha.finca,
        destino: hecha.destino,
        envioCentavos: hecha.envioCentavos,
        hora: _hora(DateTime.now()),
        km:
            double.tryParse(
              hecha.distancia.split(' ').first.replaceAll(',', '.'),
            ) ??
            0,
        productos: hecha.productos.map((p) => p.texto).join(' • '),
      ));
    });
    mostrarAvisoFlotante(context, 'Entrega completada (simulado)'.tr);
  }

  static String _hora(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  /// Abre el WhatsApp del repartidor con un saludo para el cliente.
  void _contactar() {
    final compartidor = Compartidor.instancia;
    if (!compartidor.puedeAbrir) {
      mostrarAvisoFlotante(
        context,
        'Aquí no se puede abrir WhatsApp.'.tr,
        tipo: TipoAviso.info,
      );
      return;
    }
    final entrega = _actual!;
    compartidor.abrir(
      enlaceWhatsApp(
        entrega.telefono,
        'Hola {0}, soy tu repartidor de Surca. Llevo tu pedido #{1}.'.trCon([
          entrega.cliente,
          entrega.numero,
        ]),
      ),
    );
  }

  PanelRepartidorAmplio _panel(BuildContext context) => PanelRepartidorAmplio(
    entrega: _actual,
    disponibles: _porTomar,
    canton: _canton,
    hoy: _hoy,
    enLinea: _enLinea,
    alCambiarLinea: _cambiarLinea,
    alTomar: _tomar,
    alDescartar: _descartar,
    alRestaurar: _restaurar,
    conVolver: widget.nombre == null,
    nombre: widget.nombre ?? repartidorEjemplo.nombre,
    calificacion: _calificacion,
    real: _real,
    // La pestaña "Perfil" del teléfono en computadora está en la esquina.
    pestana: _pestana > 3 ? 0 : _pestana,
    entregado: _entregado,
    alElegir: _elegirPestana,
    alConfirmar: _confirmarLlegada,
    alContactar: _contactar,
    alReportar: _reportar,
  );

  void _reportar() => mostrarAvisoFlotante(
    context,
    'Reporte simulado: todavía no se envía a nadie.'.tr,
    tipo: TipoAviso.info,
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // El cantón del perfil también cambia qué pedidos se ven.
    listenable: Listenable.merge([
      AlmacenDisponibilidad.cambios,
      AlmacenRepartidor.cambios,
    ]),
    builder: (context, _) => _segunRevision(context),
  );

  Widget _segunRevision(BuildContext context) {
    // Sin respuesta no se deja pasar: se ofrece intentar otra vez.
    if (_revisando) {
      return Scaffold(
        body: Center(
          child: _errorRevision == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_errorRevision!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _cargarRevision,
                      child: Text('Reintentar'.tr),
                    ),
                  ],
                ),
        ),
      );
    }
    final revision = _revision;
    if (revision != null && revision.estado != 'aprobado') {
      return RevisionPendiente(
        cuenta: _cuenta,
        revision: revision,
        alActualizar: _cargarRevision,
      );
    }
    return _vista(context);
  }

  Widget _vista(BuildContext context) {
    // En computadora hay un diseño propio, con menú a la izquierda.
    if (RielCatalogo.deComputadora(context)) {
      return Scaffold(body: SafeArea(child: _panel(context)));
    }
    return Scaffold(
      body: SafeArea(
        child: Centrado(
          ancho: 640,
          child: Column(
            children: [
              ValueListenableBuilder(
                valueListenable: AlmacenRepartidor.cambios,
                builder: (context, _, _) => _Cabecera(
                  entregado: !_ocupado,
                  nombre: widget.nombre,
                  enPerfil: _pestana == 4,
                  enLinea: _enLinea,
                  alCambiarLinea: _cambiarLinea,
                  alVerPerfil: () => setState(() => _pestana = 4),
                  calificacion: _calificacion,
                  alPedirSoporte: () => mostrarAvisoFlotante(
                    context,
                    'Soporte simulado: todavía no se envía a nadie.'.tr,
                    tipo: TipoAviso.info,
                  ),
                  alVerAvisos: () => mostrarAvisoFlotante(
                    context,
                    'No tienes notificaciones.'.tr,
                    tipo: TipoAviso.info,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: switch (_pestana) {
                  1 =>
                    _actual == null
                        ? SinEntrega(alVerPedidos: () => _elegirPestana(0))
                        : _pedidoActivo(context),
                  4 => PerfilTelefono(
                    cuenta: widget.nombre ?? repartidorEjemplo.nombre,
                    calificacion: _calificacion,
                    real: _real,
                    hoy: _hoy,
                    enCurso: _ocupado,
                  ),
                  _ => ListView(
                    key: ValueKey(_pestana),
                    padding: const EdgeInsets.all(16),
                    children: [_panel(context).seccion(context, angosto: true)],
                  ),
                },
              ),
              if (_pestana == 1 && _actual != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: _acciones(context),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BarraLiquida(
        actual: _pestana,
        alElegir: _elegirPestana,
        // El número son los pedidos por tomar; el punto, la entrega pendiente.
        avisos: {
          if (_enLinea && _porTomar.isNotEmpty) 0: '${_porTomar.length}',
          if (_ocupado) 1: '',
        },
        secciones: [
          (icono: Icons.list_alt_rounded, texto: 'Pedidos'.tr),
          (
            icono: _pestana == 1
                ? Icons.local_shipping_rounded
                : Icons.local_shipping_outlined,
            texto: 'En ruta'.tr,
          ),
          (icono: Icons.bar_chart_rounded, texto: 'Ganancias'.tr),
          (icono: Icons.history_rounded, texto: 'Historial'.tr),
          (
            icono: _pestana == 4
                ? Icons.person_rounded
                : Icons.person_outline_rounded,
            texto: 'Perfil'.tr,
          ),
        ],
      ),
    );
  }

  /// Confirmar la entrega. Queda fijo abajo, al alcance del pulgar.
  Widget _acciones(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: _entregado ? null : _confirmarLlegada,
        style: FilledButton.styleFrom(
          textStyle: Theme.of(context).textTheme.labelLarge!
              .copyWith(fontSize: 17, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: Icon(
          _entregado ? Icons.check_rounded : Icons.arrow_forward_rounded,
        ),
        label: Text(_entregado ? 'Entregado'.tr : 'Confirmar entrega'.tr),
      ),
    );
  }

  Widget _pedidoActivo(BuildContext context) {
    final entrega = _actual!;
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final rojo = tonoRojo(context);
    final banda = _entregado
        ? (fondo: colores.primaryContainer, letra: colores.onPrimaryContainer)
        : tonoAmarillo(context);
    TextStyle tenue() => tema.bodyMedium!.copyWith(
      fontSize: 13,
      color: colores.onSurfaceVariant,
    );
    TextStyle valor() => tema.bodyLarge!.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: colores.onSurface,
    );
    Widget tarjeta(List<Widget> hijos) => Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: hijos,
      ),
    );
    Widget parada(IconData icono, Color color, String titulo, String lugar) =>
        Row(
          children: [
            Icon(icono, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: tenue()),
                  Text(lugar, style: valor()),
                ],
              ),
            ),
          ],
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: banda.fondo,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _entregado ? 'Entrega completada'.tr : 'Entrega en progreso'.tr,
                style: tema.titleLarge!.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: banda.letra,
                ),
              ),
              Text(
                'Pedido #{0}'.trCon([entrega.numero]),
                style: TextStyle(fontSize: 14, color: banda.letra),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Un pedido real no trae mapa: solo la dirección escrita.
        if (entrega.ruta.isNotEmpty)
          MapaReal(
            key: ValueKey(entrega.numero),
            puntos: entrega.ruta,
            distancia: entrega.distancia,
            minutos: entrega.minutos,
            alto: 300,
          ),
        tarjeta([
          parada(
            Icons.check_circle_rounded,
            colores.primary,
            'Finca de origen:'.tr,
            entrega.finca,
          ),
          const SizedBox(height: 12),
          parada(
            _entregado ? Icons.check_circle_rounded : Icons.location_on_rounded,
            _entregado ? colores.primary : rojo.letra,
            'Destino:'.tr,
            entrega.destino,
          ),
        ]),
        tarjeta([
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cliente:'.tr, style: tenue()),
                    Text(entrega.cliente, style: valor()),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _contactar,
                style: FilledButton.styleFrom(
                  textStyle: Theme.of(context).textTheme.labelLarge!
                      .copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                icon: const LogoWhatsApp(),
                label: Text('Contactar'.tr),
              ),
            ],
          ),
          const Divider(height: 24),
          Text('Productos:'.tr, style: tenue()),
          for (final p in entrega.productos)
            Row(
              children: [
                Expanded(child: Text(p.texto)),
                Text(dinero(p.centavos)),
              ],
            ),
        ]),
        const SizedBox(height: 12),
        if (entrega.notas.isNotEmpty) ...[
          NotaEntrega(entrega.notas),
          const SizedBox(height: 12),
        ],
        CobroEntrega(entrega),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: _reportar,
          style: TextButton.styleFrom(
            foregroundColor: rojo.letra,
            backgroundColor: rojo.fondo,
            minimumSize: const Size.fromHeight(46),
            textStyle: Theme.of(context).textTheme.labelLarge!
                .copyWith(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          icon: const Icon(Icons.warning_amber_rounded),
          label: Text('Reportar un problema'.tr),
        ),
        const SizedBox(height: 10),
        Text(
          (entrega.pedidoId == null
                  ? 'Vista de prueba con datos simulados.'
                  : 'El costo del envío es simulado.')
              .tr,
          textAlign: TextAlign.center,
          style: tema.bodySmall!.copyWith(color: colores.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Nombre de la app, estado del repartidor y su calificación.
class _Cabecera extends StatelessWidget {
  const _Cabecera({
    required this.entregado,
    this.nombre,
    required this.enPerfil,
    required this.enLinea,
    required this.alCambiarLinea,
    required this.alPedirSoporte,
    required this.alVerAvisos,
    required this.alVerPerfil,
    required this.calificacion,
  });

  /// "4,9", o un texto si todavía no tiene.
  final String calificacion;

  /// Al pulsar la tarjeta de la cuenta.
  final VoidCallback alVerPerfil;

  /// En el perfil, en lugar de la cuenta van soporte y avisos.
  final bool enPerfil;
  final bool enLinea;
  final ValueChanged<bool> alCambiarLinea;
  final VoidCallback alPedirSoporte;
  final VoidCallback alVerAvisos;

  final bool entregado;
  final String? nombre;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final datos = AlmacenRepartidor.de(this.nombre ?? repartidorEjemplo.nombre);
    final nombre = datos.nombre;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Quien entró con su cuenta sale con "Cerrar sesión", no con flecha.
                    if (this.nombre == null && Navigator.of(context).canPop())
                      IconButton(
                        tooltip: 'Volver'.tr,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 36,
                        ),
                      ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Surca Repartidor'.tr,
                          maxLines: 1,
                          style: tema.titleMedium!.copyWith(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: colores.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: !enLinea
                              ? tonoRojo(context).fondo
                              : entregado
                              ? colores.primaryContainer
                              : tonoAmarillo(context).fondo,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8,
                              color: !enLinea
                                  ? tonoRojo(context).letra
                                  : entregado
                                  ? colores.onPrimaryContainer
                                  : tonoAmarillo(context).letra,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                !enLinea
                                    ? 'Inactivo'.tr
                                    : entregado
                                    ? 'Activo'.tr
                                    : 'En ruta'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: !enLinea
                                      ? tonoRojo(context).letra
                                      : entregado
                                      ? colores.onPrimaryContainer
                                      : tonoAmarillo(context).letra,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (enPerfil)
                      SizedBox(
                        height: 30,
                        child: FittedBox(
                          child: InterruptorDisponible(
                            valor: enLinea,
                            alCambiar: alCambiarLinea,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Claro u oscuro, a la mano en todas las pestañas.
          IconButton(
            key: const Key('cambiar_tema'),
            tooltip: colores.brightness == Brightness.dark
                ? 'Modo claro'.tr
                : 'Modo oscuro'.tr,
            onPressed: () => ControlTema.instancia.value =
                colores.brightness == Brightness.dark
                ? ThemeMode.light
                : ThemeMode.dark,
            icon: Icon(
              colores.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
          if (enPerfil) ...[
            OutlinedButton.icon(
              onPressed: alPedirSoporte,
              style: OutlinedButton.styleFrom(
                foregroundColor: colores.onSurface,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 34),
                textStyle: tema.labelLarge!.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.warning_amber_rounded, size: 15),
              label: Text('Soporte'.tr),
            ),
            IconButton(
              tooltip: 'Notificaciones'.tr,
              onPressed: alVerAvisos,
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ] else
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Solo el círculo es botón; las estrellas son informativas.
                Tooltip(
                  message: 'Ver mi perfil'.tr,
                  child: InkWell(
                    onTap: alVerPerfil,
                    customBorder: const CircleBorder(),
                    child: AvatarRepartidor(
                      nombre: nombre,
                      foto: datos.foto,
                      radio: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                // Quien recién se registra todavía no tiene calificaciones.
                EstrellasCalificacion(
                  double.tryParse(calificacion.replaceAll(',', '.')) ?? 0,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
