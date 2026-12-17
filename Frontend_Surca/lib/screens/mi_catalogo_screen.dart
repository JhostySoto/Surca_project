import 'package:flutter/material.dart';

import '../data/almacen_pagos.dart';
import '../l10n/traductor.dart';

import '../widgets/aviso_flotante.dart';

import 'package:flutter/services.dart';

import '../data/api_simulada.dart';
import '../models/filtro_catalogo.dart';
import '../models/producto.dart';
import '../tema/tema_app.dart';
import '../widgets/barra_liquida.dart';
import '../widgets/catalogo/barra_superior.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/productor/fondo_acuarela.dart';
import '../widgets/productor/pestana_catalogo_productor.dart';
import '../widgets/productor/pestana_estadisticas.dart';
import '../widgets/productor/pestana_pedidos_productor.dart';
import '../widgets/productor/pestana_perfil_productor.dart';
import '../widgets/ancho_maximo.dart';
import 'datos_productor_screen.dart';
import 'demanda_screen.dart';
import 'publicar_producto_screen.dart';
import '../l10n/textos.dart';

/// Inicio del productor: catálogo, estadísticas, pedidos y perfil, con la
/// barra de abajo y el botón para publicar otro producto.
class MiCatalogoScreen extends StatefulWidget {
  const MiCatalogoScreen({super.key, this.api});

  static const ruta = '/mi-catalogo';

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<MiCatalogoScreen> createState() => _MiCatalogoScreenState();
}

class _MiCatalogoScreenState extends State<MiCatalogoScreen> {
  static const _pestanaCatalogo = 0;

  List<Seccion> _secciones(BuildContext context) => <Seccion>[
    (
      icono: Icons.shopping_basket_outlined,
      texto: context.textos.seccionCatalogo,
    ),
    (icono: Icons.bar_chart_rounded, texto: context.textos.seccionEstadisticas),
    (icono: Icons.assignment_outlined, texto: context.textos.seccionPedidos),
    (
      icono: Icons.manage_accounts_outlined,
      texto: context.textos.seccionPerfil,
    ),
  ];

  late final ApiSimulada _api = widget.api ?? ApiSimulada();
  final _filtro = FiltroCatalogo();

  int _pestana = _pestanaCatalogo;

  // Al cambiar este número se vuelve a pedir la información.
  int _version = 0;

  @override
  void initState() {
    super.initState();
    _avisarComprobantes();
  }

  /// Al entrar, avisa si hay comprobantes de transferencia por revisar.
  Future<void> _avisarComprobantes() async {
    try {
      final recibidos = await _api.obtenerPedidosRecibidos();
      final cuantos = AlmacenPagos.instancia.porRevisar(
        recibidos.map((r) => r.pedido.id),
      );
      if (cuantos == 0 || !mounted) return;
      mostrarAvisoFlotante(
        context,
        cuantos == 1
            ? 'Tienes 1 comprobante de pago por revisar.'.tr
            : 'Tienes {0} comprobantes de pago por revisar.'.trCon([cuantos]),
        tipo: TipoAviso.info,
        duracion: const Duration(seconds: 5),
      );
    } on ApiException {
      // Sin conexión no se avisa; la sección Pedidos lo mostrará luego.
    }
  }

  @override
  void dispose() {
    _filtro.dispose();
    super.dispose();
  }

  void _irA(int pestana) {
    FocusManager.instance.primaryFocus?.unfocus();
    quitarAviso();
    if (pestana == _pestana) return;
    setState(() => _pestana = pestana);
  }

  void _avisar(String mensaje) {
    mostrarAvisoFlotante(context, mensaje);
  }

  /// Algo cambió en los productos: se vuelve a pedir la lista y se avisa.
  void _productosCambiaron(String mensaje) {
    if (!mounted) return;
    setState(() => _version++);
    _avisar(mensaje);
  }

  Future<void> _publicar() async {
    final publicado = await Navigator.of(context).push<Producto>(
      MaterialPageRoute(builder: (_) => PublicarProductoScreen(api: _api)),
    );
    if (!mounted || publicado == null) return;
    _productosCambiaron(context.textos.productoPublicado(publicado.nombre));
  }

  Future<void> _editarLocal() async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const DatosProductorScreen(editando: true),
      ),
    );
    if (!mounted || guardado != true) return;
    // Los productos nuevos saldrán con el nombre del local actualizado.
    setState(() {});
    _avisar(context.textos.localGuardado);
  }

  void _verPrediccion() {
    Navigator.of(context).pushNamed(DemandaScreen.ruta);
  }

  @override
  Widget build(BuildContext context) {
    // Se mide el ancho de la ventana con MediaQuery.sizeOf: desde 600 hay
    // espacio para un riel a un lado y se libera alto, que falta cuando el
    // teléfono está acostado.
    final conRiel = MediaQuery.sizeOf(context).width >= 600;
    // En computadora el menú va arriba, igual que en la vista del comprador.
    final arriba = RielCatalogo.deComputadora(context);
    final anchoSeccion = arriba ? 1000.0 : 720.0;
    return PopScope(
      // El gesto atrás desde otra sección regresa primero al catálogo.
      canPop: _pestana == _pestanaCatalogo,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _irA(_pestanaCatalogo);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: estiloBarra(Theme.of(context).brightness),
        child: Scaffold(
          // En computadora el botón de publicar está junto al título.
          floatingActionButton: !arriba && _pestana == _pestanaCatalogo
              ? FloatingActionButton.extended(
                  onPressed: _publicar,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    context.textos.publicarProducto,
                    style: const TextStyle(fontSize: 17),
                  ),
                )
              : null,
          body: SafeArea(
            bottom: conRiel,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (arriba)
                  BarraSuperior(
                    secciones: _secciones(context),
                    actual: _pestana,
                    alElegir: _irA,
                    filtro: _filtro,
                    sugerencia: context.textos.buscarEnMiCatalogo,
                    alBuscar: () => _irA(_pestanaCatalogo),
                  ),
                Expanded(
                  key: const ValueKey('filas'),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (conRiel && !arriba)
                        RielCatalogo(
                          secciones: _secciones(context),
                          actual: _pestana,
                          alElegir: _irA,
                        ),
                      Expanded(
                        key: const ValueKey('cuerpo'),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Paisaje fijo detrás de las cuatro secciones. El sol o
                            // la luna sube por etapas: asoma en el catálogo y llega
                            // a su lugar de siempre en el perfil.
                            FondoAcuarela(
                              etapa: _pestana / 3,
                              arco: ArcoAstro.productor,
                            ),
                            // El catálogo se queda vivo para conservar la búsqueda.
                            Offstage(
                              offstage: _pestana != _pestanaCatalogo,
                              child: PestanaCatalogoProductor(
                                api: _api,
                                version: _version,
                                filtro: _filtro,
                                alCambiar: _productosCambiaron,
                                alPublicar: _publicar,
                              ),
                            ),
                            if (_pestana == 1)
                              Centrado(
                                ancho: anchoSeccion,
                                child: PestanaEstadisticas(
                                  api: _api,
                                  version: _version,
                                  alVerPrediccion: _verPrediccion,
                                ),
                              ),
                            if (_pestana == 2)
                              Centrado(
                                ancho: anchoSeccion,
                                child: PestanaPedidosProductor(api: _api),
                              ),
                            if (_pestana == 3)
                              Centrado(
                                ancho: anchoSeccion,
                                child: PestanaPerfilProductor(
                                  alEditarLocal: _editarLocal,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: conRiel
              ? null
              : BarraLiquida(
                  secciones: _secciones(context),
                  actual: _pestana,
                  alElegir: _irA,
                ),
        ),
      ),
    );
  }
}
