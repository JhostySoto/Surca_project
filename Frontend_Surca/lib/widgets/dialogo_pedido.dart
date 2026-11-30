import 'package:flutter/material.dart';

import '../data/carrito.dart';
import '../theme/app_theme.dart';
import 'cesta_alimentos.dart';

/// Pregunta antes de enviar un pedido. Devuelve true si la persona confirma.
Future<bool> confirmarPedido(
  BuildContext context, {
  required List<String> detalles,
  required int totalCentavos,
}) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: SurcaColors.crema,
      insetPadding: const EdgeInsets.all(28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CestaAlimentos(ancho: 150),
            const SizedBox(height: 8),
            const Text(
              '¿Confirmas tu pedido?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1B1B18),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: SurcaColors.blanco,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final detalle in detalles)
                    Text(
                      detalle,
                      style: const TextStyle(fontSize: 17, height: 1.5),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    'Total: ${dinero(totalCentavos)}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: SurcaColors.verdeOscuro,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OverflowBar(
              alignment: MainAxisAlignment.spaceEvenly,
              overflowAlignment: OverflowBarAlignment.center,
              spacing: 16,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(
                      fontSize: 18,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: SurcaColors.verdeOscuro,
                    foregroundColor: SurcaColors.crema,
                    minimumSize: const Size(140, 50),
                  ),
                  child: const Text(
                    'Confirmar',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return respuesta ?? false;
}
