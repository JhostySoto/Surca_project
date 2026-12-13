import 'package:flutter/material.dart';

import '../widgets/aviso_flotante.dart';

import '../data/api_admin.dart';
import '../data/api_simulada.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/admin/vista_perfil_admin.dart';
import '../widgets/admin/vistas_admin.dart';
import '../widgets/marco_telefono.dart';
import '../l10n/traductor.dart';

/// Panel del administrador. En pantallas anchas (computadora o teléfono
/// acostado) las secciones van a un lado; en el teléfono, abajo.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, this.api});

  static const ruta = '/admin';

  /// Permite pasar otra API en las pruebas.
  final ApiAdmin? api;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final ApiAdmin _api = widget.api ?? ApiAdmin.segunLaApp();
  int _seccion = 0;
  static const _perfil = 5;

  // Al cambiar este número se vuelve a pedir la información.
  int _version = 0;

  static List<({String titulo, IconData icono})> get _secciones => [
    (titulo: 'Resumen'.tr, icono: Icons.dashboard_outlined),
    (titulo: 'Usuarios'.tr, icono: Icons.people_outline_rounded),
    (titulo: 'Productos'.tr, icono: Icons.storefront_outlined),
    (titulo: 'Pedidos'.tr, icono: Icons.receipt_long_outlined),
    (titulo: 'Registro'.tr, icono: Icons.history_rounded),
    (titulo: 'Perfil'.tr, icono: Icons.person_outline_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _usarTodoElAncho(true);
  }

  @override
  void dispose() {
    _usarTodoElAncho(false);
    super.dispose();
  }

  /// En el navegador el panel no va dentro del marco de teléfono. Se avisa
  /// después de dibujar, porque el marco está por encima de esta pantalla.
  void _usarTodoElAncho(bool si) => WidgetsBinding.instance
      .addPostFrameCallback((_) => MarcoTelefono.pantallaAncha.value = si);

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
    setState(() => _version++);
    mostrarAvisoEn(capa, mensaje, tipo: tipo);
  }

  Widget _vista() => switch (_seccion) {
    0 => VistaResumen(api: _api),
    1 => VistaUsuarios(
      api: _api,
      alCambiar: (cuenta) {
        final activo = cuenta['activo'] == true;
        _cambiar(
          titulo: 'Desactivar a {0}'.trCon([cuenta['nombre']]),
          pideMotivo: activo,
          accion: (motivo) =>
              _api.cambiarCuenta(cuenta['id'] as String, !activo, motivo),
        );
      },
    ),
    2 => VistaProductos(
      api: _api,
      alCambiar: (producto) {
        final bloqueado = producto['bloqueado'] == true;
        _cambiar(
          titulo: 'Ocultar {0}'.trCon([producto['nombre']]),
          pideMotivo: !bloqueado,
          accion: (motivo) => _api.bloquearProducto(
            producto['id'] as String,
            !bloqueado,
            motivo,
          ),
        );
      },
    ),
    3 => VistaPedidos(api: _api),
    4 => VistaRegistro(api: _api),
    _ => const VistaPerfilAdmin(),
  };

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width >= 600;
    final colores = Theme.of(context).colorScheme;
    final contenido = Column(
      children: [
        if (_api.simulada && _seccion != _perfil)
          Container(
            width: double.infinity,
            color: colores.secondaryContainer,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Datos simulados de ejemplo'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: colores.onSecondaryContainer),
            ),
          ),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              // Deslizar hacia abajo vuelve a pedir la información.
              child: RefreshIndicator(
                notificationPredicate: (aviso) =>
                    _seccion != _perfil && aviso.metrics.axis == Axis.vertical,
                onRefresh: () async => setState(() => _version++),
                child: KeyedSubtree(
                  key: ValueKey('$_seccion-$_version'),
                  child: _vista(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    final pantalla = Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        // En el teléfono no entra el título completo.
        title: Text(
          ancho
              ? 'Administración · {0}'.trCon([_secciones[_seccion].titulo])
              : _secciones[_seccion].titulo,
        ),
      ),
      body: SafeArea(
        child: ancho
            ? Row(
                children: [
                  // Se desplaza si el teléfono acostado no tiene alto.
                  LayoutBuilder(
                    builder: (context, medidas) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: medidas.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: NavigationRail(
                            selectedIndex: _seccion,
                            onDestinationSelected: (i) =>
                                setState(() => _seccion = i),
                            extended: RielCatalogo.deComputadora(context),
                            minExtendedWidth: 220,
                            labelType: RielCatalogo.deComputadora(context)
                                ? NavigationRailLabelType.none
                                : NavigationRailLabelType.all,
                            destinations: [
                              for (final s in _secciones)
                                NavigationRailDestination(
                                  icon: Icon(s.icono),
                                  label: Text(s.titulo),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: contenido),
                ],
              )
            : contenido,
      ),
      bottomNavigationBar: ancho
          ? null
          // Son seis secciones: letra pequeña para que cada nombre entre en
          // una línea.
          : NavigationBarTheme(
              data: NavigationBarTheme.of(context).copyWith(
                labelTextStyle: const WidgetStatePropertyAll(
                  TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _seccion,
                onDestinationSelected: (i) => setState(() => _seccion = i),
                destinations: [
                  for (final s in _secciones)
                    NavigationDestination(icon: Icon(s.icono), label: s.titulo),
                ],
              ),
            ),
    );
    return PopScope(
      // El gesto atrás desde otra sección regresa primero al resumen.
      canPop: _seccion == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _seccion = 0);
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
