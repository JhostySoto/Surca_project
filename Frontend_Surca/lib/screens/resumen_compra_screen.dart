import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/fotos.dart';
import '../data/almacen_pagos.dart';
import '../data/carrito.dart';
import '../data/entrega_ejemplo.dart';
import '../data/entregas.dart';
import '../data/servicio_cuentas.dart';
import '../widgets/formulario_entrega.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/aviso_flotante.dart';
import '../widgets/boton_grande.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/cobro/resumen_cobro.dart';
import '../l10n/traductor.dart';

/// Lo que le toca a cada productor dentro de la compra.
typedef ParteProductor = ({String productor, int centavos});

/// Un producto del resumen: cuántos, cuál, un detalle corto (la categoría o
/// la unidad) y cuánto cuesta en total.
typedef ArticuloCompra = ({
  int cantidad,
  String nombre,
  String? detalle,
  int centavos,
});

/// Lo último que ve el comprador antes de aceptar la compra: cómo va a pagar,
/// qué paga, el envío y el total. Devuelve lo elegido, o null si vuelve.
///
/// Dos formas: pagar al recibir, o transferir a la cuenta de cada productor y
/// subir la captura del comprobante. El productor revisa la captura antes de
/// despachar, porque podría ser falsa. Todo es simulado: no se cobra desde la
/// app.
///
/// En pantallas anchas el resumen va a la derecha con el botón de confirmar;
/// en el teléfono va arriba y el botón queda fijo abajo.
class ResumenCompraScreen extends StatefulWidget {
  const ResumenCompraScreen({
    super.key,
    required this.articulos,
    required this.subtotalCentavos,
    this.avisos = const [],
    this.partes = const [],
  });

  final List<ArticuloCompra> articulos;
  final int subtotalCentavos;

  /// Textos extra, por ejemplo cuántos productores participan.
  final List<String> avisos;

  /// Cuánto se le paga a cada productor. Sin partes no se ofrece transferir.
  final List<ParteProductor> partes;

  @override
  State<ResumenCompraScreen> createState() => _ResumenCompraScreenState();
}

class _ResumenCompraScreenState extends State<ResumenCompraScreen> {
  MetodoPago _metodo = MetodoPago.efectivo;

  /// Captura del comprobante de cada productor.
  final Map<String, Uint8List> _comprobantes = {};

  // Dónde se entrega; solo se pide si el servidor maneja entregas.
  String _canton = '';
  bool _propuesta = false;
  final _direccion = TextEditingController();
  final _telefono = TextEditingController();

  @override
  void initState() {
    super.initState();
    Entregas.elegida = null;
    _prepararEntrega();
  }

  /// Propone la última dirección usada o los datos del perfil.
  Future<void> _prepararEntrega() async {
    await Entregas.instancia.cargar();
    if (!mounted || !Entregas.instancia.activo) return;
    final ultima = Entregas.instancia.ultima;
    final usuario = ServicioCuentas.instancia.usuarioActual;
    setState(() {
      _propuesta = true;
      _canton = ultima?.canton ?? usuario?.sector ?? '';
      _direccion.text = ultima?.direccion ?? '';
      _telefono.text = ultima?.telefono ?? usuario?.telefono ?? '';
    });
  }

  @override
  void dispose() {
    _direccion.dispose();
    _telefono.dispose();
    super.dispose();
  }

  /// Guarda lo elegido para los pedidos. Falso si falta algo.
  bool _entregaLista() {
    if (!Entregas.instancia.activo) return true;
    final DatosEntrega datos = (
      direccion: _direccion.text.trim(),
      canton: _canton,
      telefono: _telefono.text,
      pago: _transfiere ? 'transferencia' : 'al_recibir',
    );
    final falta = faltaEnEntrega(datos);
    if (falta != null) {
      mostrarAvisoFlotante(context, falta.tr, tipo: TipoAviso.error);
      return false;
    }
    Entregas.elegida = datos;
    return true;
  }

  int get _total => widget.subtotalCentavos + costoEnvioSimuladoCentavos;
  bool get _transfiere => _metodo == MetodoPago.transferencia;

  Future<void> _subir(String productor) async {
    try {
      final foto = await AlmacenPagos.elegirComprobante(origenComprobante);
      if (foto == null || !mounted) return;
      setState(() => _comprobantes[productor] = foto);
    } on FotoNoAdmitida catch (e) {
      if (mounted) mostrarError(context, e.mensaje);
    }
  }

  void _quitar(String productor) {
    setState(() => _comprobantes.remove(productor));
    mostrarAvisoFlotante(context, 'Comprobante eliminado'.tr);
  }

  void _confirmar() {
    if (!_transfiere) {
      if (!_entregaLista()) return;
      Navigator.of(context)
          .pop<PagoElegido>((forma: FormaDePago.alRecibir, comprobantes: {}));
      return;
    }
    final pagos = AlmacenPagos.instancia;
    if (widget.partes.any((p) => pagos.cuentaDe(p.productor) == null)) {
      mostrarAvisoFlotante(
        context,
        'Un productor aún no registró su cuenta. Elige pago al recibir.'.tr,
        tipo: TipoAviso.error,
      );
      return;
    }
    if (widget.partes.any((p) => !_comprobantes.containsKey(p.productor))) {
      mostrarAvisoFlotante(
        context,
        'Sube el comprobante de cada transferencia.'.tr,
        tipo: TipoAviso.error,
      );
      return;
    }
    if (!_entregaLista()) return;
    Navigator.of(context).pop<PagoElegido>((
      forma: FormaDePago.transferencia,
      comprobantes: Map.of(_comprobantes),
    ));
  }

  /// Forma de pago, monto en efectivo o datos para transferir, y avisos.
  List<Widget> _formaDePago(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final notaStyle = tema.bodyMedium!.copyWith(
      fontSize: 15,
      color: colores.secondary,
    );
    return [
      if (Entregas.instancia.activo) ...[
        Text(
          '¿Dónde te lo entregamos?'.tr,
          style: tema.headlineSmall!.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: colores.onSurface,
          ),
        ),
        const SizedBox(height: 14),
        CamposEntrega(
          // Al llegar la dirección guardada el selector se vuelve a armar.
          key: ValueKey(_propuesta),
          canton: _canton,
          alElegirCanton: (v) => setState(() => _canton = v),
          direccion: _direccion,
          telefono: _telefono,
        ),
        const SizedBox(height: 22),
      ],
      Text(
        '¿Cómo vas a pagar?'.tr,
        style: tema.headlineSmall!.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: colores.onSurface,
        ),
      ),
      const SizedBox(height: 14),
      OpcionPago(
        clave: 'opcion_efectivo',
        elegida: !_transfiere,
        icono: Icons.payments_outlined,
        titulo: 'Pago al recibir (efectivo)'.tr,
        detalle: 'Pagas en efectivo cuando recibes tu pedido.'.tr,
        alTocar: () => setState(() => _metodo = MetodoPago.efectivo),
      ),
      if (widget.partes.isNotEmpty) ...[
        const SizedBox(height: 12),
        OpcionPago(
          clave: 'opcion_transferencia',
          elegida: _transfiere,
          icono: Icons.account_balance_outlined,
          titulo: 'Transferencia bancaria'.tr,
          detalle:
              'Transfieres a la cuenta de cada productor y subes la '
                      'captura del comprobante.'
                  .tr,
          alTocar: () => setState(() => _metodo = MetodoPago.transferencia),
        ),
      ],
      const SizedBox(height: 14),
      // Cambia con un fundido suave al elegir otra forma de pago.
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _transfiere
            ? Column(
                key: const ValueKey('transferencia'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Transfiere desde tu banco a cada productor y sube '
                            'la captura del comprobante. El productor '
                            'la revisa antes de despachar tu pedido.'
                        .tr,
                    style: notaStyle,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'El envío ({0}) se paga al repartidor al recibir.'.trCon([
                      dinero(costoEnvioSimuladoCentavos),
                    ]),
                    style: notaStyle,
                  ),
                  for (final parte in widget.partes)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: TarjetaTransferencia(
                        parte: parte,
                        cuenta: AlmacenPagos.instancia.cuentaDe(
                          parte.productor,
                        ),
                        comprobante: _comprobantes[parte.productor],
                        alSubir: () => _subir(parte.productor),
                        alQuitar: () => _quitar(parte.productor),
                      ),
                    ),
                ],
              )
            : const SizedBox.shrink(key: ValueKey('efectivo')),
      ),
      for (final aviso in widget.avisos)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: _Nota(texto: aviso),
        ),
    ];
  }

  Widget _botonConfirmar() => BotonGrande(
    texto: 'Confirmar compra'.tr,
    icono: Icons.check_rounded,
    onPressed: _confirmar,
  );

  Widget _notaSimulada(BuildContext context) => Text(
    'Envío y forma de pago simulados: no se cobra desde la app.'.tr,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall!.copyWith(
      fontSize: 12,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Resumen de tu compra'.tr),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(44),
          child: PasosCompra(),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, medidas) {
            final ancha = medidas.maxWidth >= 860;
            final resumen = TarjetaLoQuePagas(
              articulos: widget.articulos,
              totalCentavos: _total,
              pie: ancha
                  ? [
                      const SizedBox(height: 18),
                      _botonConfirmar(),
                      const SizedBox(height: 8),
                      _notaSimulada(context),
                    ]
                  : const [],
            );
            if (ancha) {
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(32, 32, 32, 32),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 11,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _formaDePago(context),
                          ),
                        ),
                        const SizedBox(width: 40),
                        Expanded(flex: 8, child: resumen),
                      ],
                    ),
                  ),
                ),
              );
            }
            return Centrado(
              ancho: 640,
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      key: const Key('lista_pago'),
                      padding: const EdgeInsets.all(16),
                      children: [
                        resumen,
                        const SizedBox(height: 22),
                        ..._formaDePago(context),
                      ],
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: colores.outlineVariant),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                      child: Column(
                        children: [
                          _botonConfirmar(),
                          // En computadora basta con la flecha de arriba.
                          if (!RielCatalogo.deComputadora(context))
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                'Volver'.tr,
                                style: const TextStyle(fontSize: 17),
                              ),
                            ),
                          _notaSimulada(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Indicador de pasos: el pedido ya está armado y falta pagar y revisar.
class PasosCompra extends StatelessWidget {
  const PasosCompra({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    Widget hecho(String texto) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_rounded, size: 18, color: colores.primary),
        const SizedBox(width: 4),
        Text(
          texto,
          style: tema.bodyMedium!.copyWith(
            fontWeight: FontWeight.w600,
            color: colores.onSurface,
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 16, right: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            hecho('1. Tu pedido'.tr),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: colores.onSurfaceVariant,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: colores.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '2. Pago y revisión'.tr,
                style: tema.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colores.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una forma de pago como tarjeta: círculo de elección, ícono, nombre y una
/// línea que explica cómo funciona.
class OpcionPago extends StatelessWidget {
  const OpcionPago({
    super.key,
    required this.clave,
    required this.elegida,
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.alTocar,
  });

  final String clave;
  final bool elegida;
  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return Semantics(
      selected: elegida,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: elegida
              ? colores.primaryContainer.withValues(alpha: 0.35)
              : colores.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: elegida ? colores.primary : colores.outlineVariant,
            width: elegida ? 2 : 1.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: Key(clave),
            borderRadius: BorderRadius.circular(16),
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    elegida
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: elegida ? colores.primary : colores.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Icon(icono, color: colores.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: tema.titleMedium!.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: colores.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          detalle,
                          style: tema.bodyMedium!.copyWith(
                            fontSize: 14,
                            color: colores.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta "Lo que vas a pagar": cada producto con su cantidad y detalle, el
/// envío y el total grande. [pie] va debajo, por ejemplo el botón.
class TarjetaLoQuePagas extends StatelessWidget {
  const TarjetaLoQuePagas({
    super.key,
    required this.articulos,
    required this.totalCentavos,
    this.pie = const [],
  });

  final List<ArticuloCompra> articulos;
  final int totalCentavos;
  final List<Widget> pie;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final precio = tema.bodyLarge!.copyWith(
      fontWeight: FontWeight.w700,
      color: colores.onSurface,
    );
    Widget pastilla(String texto, {bool fuerte = false}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fuerte
            ? colores.surfaceContainerHighest
            : colores.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: tema.labelMedium!.copyWith(
          fontWeight: fuerte ? FontWeight.w700 : FontWeight.w500,
          color: colores.onSurface,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: colores.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colores.shadow.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lo que vas a pagar'.tr,
            style: tema.titleLarge!.copyWith(
              fontWeight: FontWeight.w700,
              color: colores.onSurface,
            ),
          ),
          Text(
            'Resumen'.tr,
            style: tema.bodyMedium!.copyWith(color: colores.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          for (final a in articulos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  pastilla('${a.cantidad}x', fuerte: true),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.nombre,
                          style: tema.bodyLarge!.copyWith(
                            fontSize: 16,
                            color: colores.onSurface,
                          ),
                        ),
                        if (a.detalle != null) ...[
                          const SizedBox(height: 4),
                          pastilla(a.detalle!),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(dinero(a.centavos), style: precio),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Costo de envío (simulado)'.tr,
                  style: tema.bodyLarge!.copyWith(color: colores.secondary),
                ),
              ),
              Text(
                dinero(costoEnvioSimuladoCentavos),
                style: tema.bodyLarge!.copyWith(color: colores.secondary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _LineaPunteada(),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total a pagar:'.tr,
                  style: tema.titleMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colores.onSurface,
                  ),
                ),
              ),
              Text(
                dinero(totalCentavos),
                style: tema.headlineSmall!.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: colores.primary,
                ),
              ),
            ],
          ),
          ...pie,
        ],
      ),
    );
  }
}

/// Línea de puntos entre los productos y el total, como en un recibo.
class _LineaPunteada extends StatelessWidget {
  const _LineaPunteada();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.outlineVariant;
    return LayoutBuilder(
      builder: (context, medidas) {
        final cuantos = (medidas.maxWidth / 8).floor();
        return Row(
          children: [
            for (var i = 0; i < cuantos; i++)
              Expanded(
                child: Container(
                  height: 1.5,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: color,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Aviso suave con una hojita, por ejemplo "Tu compra es a 3 productores".
class _Nota extends StatelessWidget {
  const _Nota({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: colores.secondaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.secondary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.spa_outlined, color: colores.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(fontSize: 15, color: colores.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

/// Datos de la cuenta de un productor, el monto a transferirle y el botón para
/// subir la captura del comprobante.
class TarjetaTransferencia extends StatelessWidget {
  const TarjetaTransferencia({
    super.key,
    required this.parte,
    required this.cuenta,
    required this.comprobante,
    required this.alSubir,
    required this.alQuitar,
  });

  final ParteProductor parte;
  final DatosBancarios? cuenta;
  final Uint8List? comprobante;
  final VoidCallback alSubir;

  /// Borra la captura subida para poder elegir otra o pagar al recibir.
  final VoidCallback alQuitar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final cuenta = this.cuenta;
    final comprobante = this.comprobante;
    final etiqueta = tema.bodyMedium!.copyWith(
      fontSize: 15,
      color: colores.secondary,
    );
    final valor = tema.bodyLarge!.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: colores.onSurface,
    );

    Widget fila(String nombre, String dato, {bool copiable = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(width: 92, child: Text(nombre, style: etiqueta)),
          Expanded(child: Text(dato, style: valor)),
          if (copiable)
            IconButton(
              tooltip: 'Copiar número'.tr,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.copy_rounded, size: 20),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: dato));
                mostrarAvisoFlotante(context, 'Número copiado'.tr);
              },
            ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Transfiere a {0}'.trCon([parte.productor]),
                  style: tema.titleMedium!.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colores.onSurface,
                  ),
                ),
              ),
              Text(
                dinero(parte.centavos),
                style: tema.titleLarge!.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: colores.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (cuenta == null)
            Text(
              'Este productor todavía no registró su cuenta. Elige pago al '
                      'recibir.'
                  .tr,
              style: etiqueta.copyWith(color: colores.error),
            )
          else ...[
            fila('Banco'.tr, cuenta.banco),
            fila('Cuenta'.tr, cuenta.tipo.etiqueta),
            fila('Número'.tr, cuenta.numero, copiable: true),
            fila('Titular'.tr, cuenta.titular),
            if (cuenta.esSimulado)
              Text(
                'Datos de prueba: no transfieras dinero real.'.tr,
                style: tema.bodySmall!.copyWith(
                  fontSize: 13,
                  color: colores.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 10),
            if (comprobante == null)
              OutlinedButton.icon(
                key: Key('subir_comprobante_${parte.productor}'),
                onPressed: alSubir,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(
                  'Subir comprobante'.tr,
                  style: const TextStyle(fontSize: 16),
                ),
              )
            else ...[
              Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: colores.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Comprobante listo'.tr,
                      style: valor.copyWith(color: colores.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Vista previa: al tocarla se abre en grande.
              Semantics(
                button: true,
                label: 'Ver comprobante en grande'.tr,
                child: Material(
                  color: colores.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key('ampliar_comprobante_${parte.productor}'),
                    onTap: () => verComprobanteAmpliado(
                      context,
                      comprobante,
                      alEliminar: alQuitar,
                    ),
                    child: Stack(
                      children: [
                        Image.memory(
                          comprobante,
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => SizedBox(
                            height: 170,
                            child: Center(
                              child: Icon(
                                Icons.receipt_long_rounded,
                                size: 48,
                                color: colores.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.zoom_out_map_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Toca para ampliar'.tr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('cambiar_comprobante_${parte.productor}'),
                      onPressed: alSubir,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                      ),
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: Text('Cambiar'.tr),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('eliminar_comprobante_${parte.productor}'),
                      onPressed: alQuitar,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        foregroundColor: colores.error,
                        side: BorderSide(color: colores.error),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text('Eliminar'.tr),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Muestra el comprobante a pantalla completa, con zoom al pellizcar. Si se
/// pasa [alEliminar], incluye un botón para borrarlo.
Future<void> verComprobanteAmpliado(
  BuildContext context,
  Uint8List comprobante, {
  VoidCallback? alEliminar,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black,
    builder: (contexto) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Center(
                  child: Image.memory(
                    comprobante,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.broken_image_rounded,
                      size: 64,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton.filledTonal(
                key: const Key('cerrar_comprobante_ampliado'),
                tooltip: 'Cerrar'.tr,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(contexto).pop(),
              ),
            ),
            if (alEliminar != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: FilledButton.icon(
                  key: const Key('eliminar_comprobante_ampliado'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: Theme.of(contexto).colorScheme.error,
                    foregroundColor: Theme.of(contexto).colorScheme.onError,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(
                    'Eliminar comprobante'.tr,
                    style: const TextStyle(fontSize: 16),
                  ),
                  onPressed: () {
                    Navigator.of(contexto).pop();
                    alEliminar();
                  },
                ),
              ),
            Positioned(
              top: 18,
              right: 16,
              child: Text(
                'Pellizca para hacer zoom'.tr,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
