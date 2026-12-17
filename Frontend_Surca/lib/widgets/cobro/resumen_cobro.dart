import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/carrito.dart';
import '../../l10n/traductor.dart';

/// Formas de pago que se muestran. Ninguna mueve dinero real: solo queda
/// anotado cómo se va a pagar al recibir.
enum MetodoPago {
  efectivo('Efectivo', Icons.payments_outlined),
  transferencia('Transferencia bancaria', Icons.swap_horiz_rounded),
  qr('Pago con QR Surca', Icons.qr_code_2_rounded);

  const MetodoPago(this._etiqueta, this.icono);

  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
  final IconData icono;
}

/// Una fila del resumen: qué se cobra y cuánto.
typedef FilaCobro = ({String etiqueta, int centavos});

/// Recuadro con lo que se cobra, línea por línea, y el total grande abajo.
class TarjetaResumenCobro extends StatelessWidget {
  const TarjetaResumenCobro({
    super.key,
    required this.filas,
    required this.totalCentavos,
    this.titulo = 'Resumen de cobro',
  });

  final String titulo;
  final List<FilaCobro> filas;
  final int totalCentavos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo.tr,
            style: tema.titleMedium!.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colores.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          for (final fila in filas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      fila.etiqueta,
                      style: tema.bodyLarge!.copyWith(
                        fontSize: 16,
                        color: colores.secondary,
                      ),
                    ),
                  ),
                  Text(
                    dinero(fila.centavos),
                    style: tema.bodyLarge!.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colores.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          Divider(height: 22, color: colores.outlineVariant),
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
        ],
      ),
    );
  }
}

/// Lista de formas de pago; la elegida queda marcada con un visto.
class SelectorMetodoPago extends StatelessWidget {
  const SelectorMetodoPago({
    super.key,
    required this.valor,
    required this.alCambiar,
    this.detalleEfectivo,
    this.opciones = MetodoPago.values,
    this.etiquetaDe,
  });

  /// Formas que se ofrecen, en orden.
  final List<MetodoPago> opciones;

  /// Cambia el texto de una forma, por ejemplo "Pago al recibir".
  final String Function(MetodoPago)? etiquetaDe;

  final MetodoPago valor;
  final ValueChanged<MetodoPago> alCambiar;

  /// Texto pequeño bajo "Efectivo" cuando está elegido, por ejemplo el vuelto.
  final String? detalleEfectivo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (final metodo in opciones) ...[
          Semantics(
            selected: metodo == valor,
            button: true,
            child: Material(
              color: metodo == valor
                  ? colores.primaryContainer.withValues(alpha: 0.45)
                  : colores.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: metodo == valor
                      ? colores.primary
                      : colores.outlineVariant,
                  width: metodo == valor ? 2 : 1.5,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => alCambiar(metodo),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        metodo == valor
                            ? Icons.check_circle_rounded
                            : metodo.icono,
                        color: metodo == valor
                            ? colores.primary
                            : colores.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              etiquetaDe?.call(metodo) ?? metodo.etiqueta,
                              style: tema.bodyLarge!.copyWith(
                                fontSize: 17,
                                fontWeight: metodo == valor
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: colores.onSurface,
                              ),
                            ),
                            if (metodo == MetodoPago.efectivo &&
                                metodo == valor &&
                                detalleEfectivo != null)
                              Text(
                                detalleEfectivo!,
                                style: tema.bodySmall!.copyWith(
                                  fontSize: 13,
                                  color: colores.secondary,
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
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Lee un monto escrito a mano ("10", "10,50" o "10.50") y lo pasa a centavos.
/// Devuelve null si no es un número.
int? centavosDeTexto(String texto) {
  final limpio = texto.trim().replaceAll(',', '.');
  if (limpio.isEmpty) return null;
  final valor = double.tryParse(limpio);
  if (valor == null || valor < 0) return null;
  return (valor * 100).round();
}

/// Campo "Monto recibido" y el vuelto que hay que entregar.
class CampoEfectivo extends StatelessWidget {
  const CampoEfectivo({
    super.key,
    required this.controlador,
    required this.totalCentavos,
    this.etiqueta = 'Monto recibido',
    this.etiquetaVuelto = 'Vuelto a entregar',
  });

  final TextEditingController controlador;
  final int totalCentavos;
  final String etiqueta;
  final String etiquetaVuelto;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: ListenableBuilder(
        listenable: controlador,
        builder: (context, _) {
          final recibido = centavosDeTexto(controlador.text);
          final falta = recibido != null && recibido < totalCentavos;
          return Column(
            children: [
              TextField(
                controller: controlador,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                textAlign: TextAlign.end,
                style: tema.titleMedium!.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  labelText: etiqueta.tr,
                  prefixText: '\$ ',
                  errorText: falta ? 'Es menos que el total'.tr : null,
                  filled: true,
                  fillColor: colores.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${etiquetaVuelto.tr}:',
                      style: tema.bodyLarge!.copyWith(
                        fontSize: 16,
                        color: colores.secondary,
                      ),
                    ),
                  ),
                  Text(
                    recibido == null || falta
                        ? '—'
                        : dinero(recibido - totalCentavos),
                    style: tema.titleMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colores.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Texto del vuelto para mostrar bajo "Efectivo", o null si no aplica.
String? detalleVuelto(String texto, int totalCentavos) {
  final recibido = centavosDeTexto(texto);
  if (recibido == null || recibido < totalCentavos) return null;
  return 'Paga con {0} (Cambio: {1})'.trCon([
    dinero(recibido),
    dinero(recibido - totalCentavos),
  ]);
}
