/// Datos de una entrega para la vista del repartidor. Todo es simulado: el
/// reparto todavía no existe en la API ni en la base de datos.
library;

/// Costo de envío que se muestra antes de confirmar una compra. Es simulado y
/// todavía no se guarda en el pedido.
const costoEnvioSimuladoCentavos = 150;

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
  });

  final String numero;
  final String finca;
  final String destino;
  final String cliente;
  final List<ProductoEntrega> productos;
  final String notas;
  final String distancia;
  final int minutos;
  final int envioCentavos;

  int get productosCentavos =>
      productos.fold(0, (suma, p) => suma + p.centavos);

  int get totalCentavos => productosCentavos + envioCentavos;
}

/// Repartidor de ejemplo (simulado).
const repartidorEjemplo = (nombre: 'Carlos M.', calificacion: '4,9');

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
  distancia: '2,4 km',
  minutos: 12,
  envioCentavos: costoEnvioSimuladoCentavos,
);
