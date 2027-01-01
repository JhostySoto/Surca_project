/// Datos de una entrega para la vista del repartidor. Todo es simulado: el
/// reparto todavía no existe en la API ni en la base de datos.
library;

import 'package:latlong2/latlong.dart';

import 'almacen_pagos.dart';
import 'ruta_ejemplo.dart';

/// Costo de envío que se muestra antes de confirmar una compra. Es simulado y
/// todavía no se guarda en el pedido.
const costoEnvioSimuladoCentavos = 150;

/// Los pedidos de ejemplo no llevan número, para no escribirle a un extraño.
/// Para probar con uno propio: --dart-define=SURCA_TELEFONO_PRUEBA=09XXXXXXXX
const telefonoDePrueba = String.fromEnvironment('SURCA_TELEFONO_PRUEBA');

/// Chat de WhatsApp con [telefono] y [mensaje] ya escrito. Sin número,
/// WhatsApp deja elegir el chat.
Uri enlaceWhatsApp(String telefono, String mensaje) {
  var numero = telefono.replaceAll(RegExp(r'[^0-9]'), '');
  // Un celular de Ecuador 09... se escribe 5939...
  if (numero.startsWith('0')) numero = '593${numero.substring(1)}';
  return Uri.parse(
    'https://wa.me/$numero?text=${Uri.encodeComponent(mensaje)}',
  );
}

/// Un producto de la entrega, ya escrito como se lee: "1x Papa chola (5 lb)".
typedef ProductoEntrega = ({String texto, int centavos});

/// Entrega que el repartidor tiene en curso.
class EntregaSimulada {
  const EntregaSimulada({
    required this.numero,
    required this.finca,
    required this.destino,
    required this.cliente,
    required this.productos,
    required this.notas,
    required this.distancia,
    required this.minutos,
    required this.envioCentavos,
    this.ruta = rutaEjemplo,
    this.pago = FormaDePago.alRecibir,
    this.telefono = telefonoDePrueba,
    this.canton = 'Loja, Loja',
    this.pedidoId,
  });

  /// El pedido real; null en las entregas de ejemplo, que además traen mapa.
  final String? pedidoId;

  final String numero;
  final String finca;
  final String destino;
  final String cliente;

  /// Cantón del pedido, como "Cantón, Provincia".
  final String canton;
  final List<ProductoEntrega> productos;
  final String notas;
  final String distancia;
  final int minutos;
  final int envioCentavos;

  /// Camino por las calles, de la finca al destino.
  final List<LatLng> ruta;

  /// Celular del cliente para escribirle. Vacío si no se conoce.
  final String telefono;

  /// Cómo eligió pagar el comprador al hacer el pedido.
  final FormaDePago pago;

  /// Con transferencia ya está pagado y no se cobra al entregar.
  bool get seCobraAlEntregar => pago == FormaDePago.alRecibir;

  int get productosCentavos =>
      productos.fold(0, (suma, p) => suma + p.centavos);

  int get totalCentavos => productosCentavos + envioCentavos;
}

/// Repartidor de ejemplo (simulado).
const repartidorEjemplo = (nombre: 'Carlos M.', calificacion: '4,9');

/// Resumen del día del repartidor de ejemplo (simulado).
const resumenEjemplo = (enLinea: '3,5 h', recorrido: '12,6 km');

/// Entrega de ejemplo (simulada). Nombres y direcciones son inventados.
const entregaEjemplo = EntregaSimulada(
  numero: '2048',
  finca: 'Granja El Mirador',
  destino: 'Av. Orillas del Zamora, Loja',
  cliente: 'Alejandro Torres',
  productos: [
    (texto: '1x Papa chola (5 lb)', centavos: 300),
    (texto: '1x Queso fresco', centavos: 275),
  ],
  notas: 'Tocar timbre, casa esquinera crema',
  distancia: '3,3 km',
  minutos: 6,
  envioCentavos: costoEnvioSimuladoCentavos,
);

/// Otros pedidos que esperan repartidor (simulados), además del de ejemplo.
const pedidosExtraEjemplo = <EntregaSimulada>[
  EntregaSimulada(
    numero: '2049',
    finca: 'Finca La Esperanza',
    destino: 'La Tebaida, Loja',
    cliente: 'María Prueba',
    productos: [(texto: '1x Cubeta de huevos', centavos: 450)],
    notas: 'Entregar en la tienda de la esquina',
    distancia: '6,8 km',
    minutos: 11,
    envioCentavos: costoEnvioSimuladoCentavos,
    ruta: rutaEjemplo2,
    pago: FormaDePago.transferencia,
  ),
  EntregaSimulada(
    numero: '2050',
    finca: 'Hacienda San Pedro',
    destino: 'San Sebastián, Loja',
    cliente: 'Juan Prueba',
    productos: [
      (texto: '6x Mango', centavos: 300),
      (texto: '10x Plátano verde', centavos: 150),
    ],
    notas: 'Llamar al llegar',
    distancia: '2,7 km',
    minutos: 5,
    envioCentavos: costoEnvioSimuladoCentavos,
    ruta: rutaEjemplo3,
  ),
];

/// Una entrega ya terminada. El envío es lo que gana el repartidor.
typedef EntregaHecha = ({
  String numero,
  String finca,
  String destino,
  int envioCentavos,
  String hora,
  double km,
  String productos,
});

/// Entregas de hoy (simuladas).
const entregasHoyEjemplo = <EntregaHecha>[
  (
    numero: '2047',
    finca: 'Finca La Esperanza',
    destino: 'Centro, Loja',
    envioCentavos: costoEnvioSimuladoCentavos,
    hora: '15:30',
    km: 4.2,
    productos: '1x Papa chola (5 lb) • 1x Queso fresco',
  ),
  (
    numero: '2046',
    finca: 'Hacienda San Pedro',
    destino: 'La Tebaida, Loja',
    envioCentavos: costoEnvioSimuladoCentavos,
    hora: '13:15',
    km: 5.8,
    productos: '1x Cubeta de huevos',
  ),
  (
    numero: '2045',
    finca: 'Granja El Mirador',
    destino: 'San Sebastián, Loja',
    envioCentavos: costoEnvioSimuladoCentavos,
    hora: '11:05',
    km: 2.6,
    productos: '6x Mango • 10x Plátano verde',
  ),
];

/// Entregas por día de una semana de ejemplo (simulada).
const entregasSemanaEjemplo = <({String dia, int entregas})>[
  (dia: 'Lun', entregas: 4),
  (dia: 'Mar', entregas: 5),
  (dia: 'Mié', entregas: 6),
  (dia: 'Jue', entregas: 3),
  (dia: 'Vie', entregas: 5),
  (dia: 'Sáb', entregas: 7),
  (dia: 'Dom', entregas: 0),
];
