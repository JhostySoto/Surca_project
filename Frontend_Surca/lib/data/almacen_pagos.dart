import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/traductor.dart';
import 'fotos.dart';

/// Tipos de cuenta que se usan en los bancos de Ecuador.
enum TipoCuenta {
  ahorros('Ahorros'),
  corriente('Corriente');

  const TipoCuenta(this._etiqueta);
  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// La cuenta donde un productor recibe las transferencias.
class DatosBancarios {
  const DatosBancarios({
    required this.titular,
    required this.banco,
    required this.tipo,
    required this.numero,
    this.esSimulado = false,
  });

  /// Nombre de la persona dueña de la cuenta.
  final String titular;
  final String banco;
  final TipoCuenta tipo;

  /// Solo dígitos.
  final String numero;

  /// Verdadero en las cuentas de los locales de muestra, que no existen.
  final bool esSimulado;
}

/// Cómo eligió pagar el comprador.
enum FormaDePago {
  alRecibir('Pago al recibir'),
  transferencia('Transferencia bancaria');

  const FormaDePago(this._etiqueta);
  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// En qué va la revisión del comprobante de una transferencia.
enum EstadoComprobante {
  porRevisar('Comprobante por revisar'),
  valido('Pago verificado'),
  rechazado('Comprobante no válido');

  const EstadoComprobante(this._etiqueta);
  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// El pago de un pedido. Con transferencia lleva la captura del comprobante,
/// que el productor revisa antes de despachar: una captura se puede falsificar.
class PagoPedido {
  const PagoPedido({
    required this.forma,
    this.comprobante,
    this.estado = EstadoComprobante.porRevisar,
  });

  final FormaDePago forma;
  final Uint8List? comprobante;
  final EstadoComprobante estado;

  bool get esTransferencia => forma == FormaDePago.transferencia;

  /// Si el productor ya puede confirmar y despachar el pedido.
  bool get permiteDespachar =>
      !esTransferencia || estado == EstadoComprobante.valido;
}

/// Lo que eligió el comprador en el resumen de compra: la forma de pago y,
/// con transferencia, un comprobante por cada productor (nombre del local).
typedef PagoElegido = ({
  FormaDePago forma,
  Map<String, Uint8List> comprobantes,
});

/// Cuentas bancarias de los productores y pagos de los pedidos.
///
/// SIMULADO: vive solo en memoria de este teléfono mientras la API no guarde
/// pagos. No se mueve dinero desde la app; el comprador transfiere desde su
/// banco y sube la captura.
class AlmacenPagos extends ChangeNotifier {
  AlmacenPagos._();

  static final instancia = AlmacenPagos._();

  /// Abre la galería para elegir la captura. Las pruebas lo reemplazan.
  static ElegirFoto elegirComprobante = elegirFotoDelTelefono;

  /// Cuentas de muestra de los locales simulados, para poder probar la
  /// transferencia sin registrar una. Los datos no son reales.
  static const _cuentasEjemplo = <String, DatosBancarios>{
    'Finca La Esperanza': DatosBancarios(
      titular: 'Titular de prueba (simulado)',
      banco: 'Banco de prueba',
      tipo: TipoCuenta.ahorros,
      numero: '0000001111',
      esSimulado: true,
    ),
    'Hacienda San Pedro': DatosBancarios(
      titular: 'Titular de prueba (simulado)',
      banco: 'Banco de prueba',
      tipo: TipoCuenta.corriente,
      numero: '0000002222',
      esSimulado: true,
    ),
    'Granja El Mirador': DatosBancarios(
      titular: 'Titular de prueba (simulado)',
      banco: 'Banco de prueba',
      tipo: TipoCuenta.ahorros,
      numero: '0000003333',
      esSimulado: true,
    ),
  };

  final Map<String, DatosBancarios> _cuentas = {};
  final Map<String, PagoPedido> _pagos = {};

  /// La cuenta de un local, o null si todavía no la registró.
  DatosBancarios? cuentaDe(String nombreLocal) =>
      _cuentas[nombreLocal] ?? _cuentasEjemplo[nombreLocal];

  void guardarCuenta(String nombreLocal, DatosBancarios datos) {
    _cuentas[nombreLocal] = datos;
    notifyListeners();
  }

  PagoPedido? pagoDe(String pedidoId) => _pagos[pedidoId];

  void registrarPago(String pedidoId, PagoPedido pago) {
    _pagos[pedidoId] = pago;
    notifyListeners();
  }

  /// Anota cómo se paga un pedido recién creado del local [productor].
  void registrarElegido(String pedidoId, String productor, PagoElegido pago) =>
      registrarPago(
        pedidoId,
        PagoPedido(
          forma: pago.forma,
          comprobante: pago.comprobantes[productor],
        ),
      );

  /// El productor marca el comprobante como válido o no válido.
  void revisar(String pedidoId, EstadoComprobante estado) {
    final pago = _pagos[pedidoId];
    if (pago == null) return;
    _pagos[pedidoId] = PagoPedido(
      forma: pago.forma,
      comprobante: pago.comprobante,
      estado: estado,
    );
    notifyListeners();
  }

  /// Cuántos de estos pedidos tienen un comprobante sin revisar.
  int porRevisar(Iterable<String> pedidoIds) => pedidoIds
      .where(
        (id) =>
            _pagos[id]?.esTransferencia == true &&
            _pagos[id]!.estado == EstadoComprobante.porRevisar,
      )
      .length;

  /// Borra todo. Lo usan las pruebas.
  void limpiar() {
    _cuentas.clear();
    _pagos.clear();
    elegirComprobante = elegirFotoDelTelefono;
  }
}

/// Origen de la captura: siempre la galería, donde queda la del banco.
const origenComprobante = ImageSource.gallery;
