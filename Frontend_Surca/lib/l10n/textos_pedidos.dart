import '../models/pedido.dart';
import 'app_localizations.dart';

/// Textos del carrito y de los pedidos que dependen de un dato: montos, unidades
/// y estados. Los montos llegan en centavos y el ARB les da el formato del idioma.
extension TextosPedidos on AppLocalizations {
  /// "$1.234,50" en español y "$1,234.50" en inglés.
  String total(int centavos) => totalMonto(centavos / 100);

  String subtotal(int centavos) => subtotalMonto(centavos / 100);

  String totalDePedido(int centavos) => totalPedido(centavos / 100);

  /// "$1,25 por libra". La unidad que no está en el ARB se muestra como llega.
  String precioDe(int centavos, String unidad) =>
      precioPorUnidad(centavos / 100, nombreDeUnidad(unidad));

  String nombreDeUnidad(String unidad) => switch (unidad) {
    'libra' => nombreLibra,
    'unidad' => nombreUnidad,
    'cubeta' => nombreCubeta,
    _ => unidad,
  };

  /// "1 libra", "5 libras". Con otra unidad: "5 (atado)".
  String cantidadDe(int cantidad, String unidad) => switch (unidad) {
    'libra' => unidadLibra(cantidad),
    'unidad' => unidadUnidad(cantidad),
    'cubeta' => unidadCubeta(cantidad),
    _ => '$cantidad ($unidad)',
  };

  String estado(EstadoPedido estado) => switch (estado) {
    EstadoPedido.enviado => estadoEnviado,
    EstadoPedido.confirmado => estadoConfirmado,
    EstadoPedido.rechazado => estadoRechazado,
    EstadoPedido.entregado => estadoEntregado,
  };

  String explicacionDe(EstadoPedido estado) => switch (estado) {
    EstadoPedido.enviado => explicaEnviado,
    EstadoPedido.confirmado => explicaConfirmado,
    EstadoPedido.rechazado => explicaRechazado,
    EstadoPedido.entregado => explicaEntregado,
  };
}
