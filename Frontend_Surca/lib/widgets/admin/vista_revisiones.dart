import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';
import 'datos_admin.dart';
import 'estrellas_admin.dart';
import 'fotos_por_revisar.dart';
import 'piezas_admin.dart';
import 'revision_admin.dart';

/// Todo lo que espera la aprobación del administrador, en dos apartados: las
/// imágenes sospechosas y los repartidores nuevos.
class VistaRevisiones extends StatelessWidget {
  const VistaRevisiones({
    super.key,
    required this.api,
    required this.alertas,
    required this.repartidores,
    required this.apartado,
    required this.alElegirApartado,
    required this.alCambiar,
    required this.alRevisar,
    this.cabeza,
  });

  static const imagenes = 0;
  static const deRepartidores = 1;

  final ApiAdmin api;
  final List<Fila> alertas;

  /// Las cuentas de repartidor pendientes, con sus datos en 'reparto'.
  final List<Fila> repartidores;
  final int apartado;
  final ValueChanged<int> alElegirApartado;
  final Future<void> Function() alCambiar;
  final ValueChanged<Fila> alRevisar;
  final Widget? cabeza;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        ?cabeza,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _caja(
                  context,
                  imagenes,
                  Icons.image_search_rounded,
                  rojoAdmin(context),
                  'Revisión de imágenes'.tr,
                  alertas.length,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _caja(
                  context,
                  deRepartidores,
                  Icons.two_wheeler_rounded,
                  colores.secondary,
                  'Revisión de repartidores'.tr,
                  repartidores.length,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (apartado == imagenes) ...[
          if (api.simulada) ...[
            Text(
              'Ejemplo simulado: la IA todavía no revisa las fotos.'.tr,
              style: letraTenue(context),
            ),
            const SizedBox(height: 8),
          ],
          FotosPorRevisar(api: api, alertas: alertas, alCambiar: alCambiar),
        ] else if (repartidores.isEmpty)
          Text('No hay repartidores por aprobar.'.tr)
        else
          CajasAdmin(
            ancho: 320,
            hijos: [for (final u in repartidores) _repartidor(context, u)],
          ),
      ],
    );
  }

  /// Una de las dos cajas que eligen el apartado.
  Widget _caja(
    BuildContext context,
    int cual,
    IconData icono,
    Color color,
    String nombre,
    int cuantos,
  ) {
    final colores = Theme.of(context).colorScheme;
    final elegida = apartado == cual;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: color.withValues(alpha: elegida ? 1 : 0.3),
        width: elegida ? 2 : 1,
      ),
    );
    return Semantics(
      selected: elegida,
      button: true,
      child: Material(
        color: elegida
            ? Color.alphaBlend(
                color.withValues(alpha: 0.1),
                colores.surfaceContainerLow,
              )
            : colores.surfaceContainerLow,
        shape: forma,
        child: InkWell(
          key: Key('apartado_$cual'),
          customBorder: forma,
          onTap: () => alElegirApartado(cual),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icono, size: 22, color: color),
                    const Spacer(),
                    Text(
                      '$cuantos',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  nombre,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _repartidor(BuildContext context, Fila u) {
    final colores = Theme.of(context).colorScheme;
    final datos = u['reparto'] as Map;
    final placa = '${datos['placa'] ?? ''}';
    return TarjetaAdmin(
      franja: colores.secondary,
      relleno: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${u['nombre']}',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Pastilla(
                'En revisión'.tr,
                fondo: colores.secondary.withValues(alpha: 0.16),
                letra: colores.secondary,
              ),
            ],
          ),
          const SizedBox(height: 6),
          EstrellasAdmin(u),
          const SizedBox(height: 14),
          DatoRepartidor(Icons.mail_outline_rounded, 'Correo'.tr, u['correo']),
          DatoRepartidor(Icons.phone_outlined, 'Celular'.tr, datos['telefono']),
          DatoRepartidor(
            Icons.two_wheeler_rounded,
            'Vehículo'.tr,
            datos['vehiculo'],
          ),
          if (placa.isNotEmpty)
            DatoRepartidor(Icons.pin_outlined, 'Número de placa'.tr, placa),
          DatoRepartidor(Icons.place_outlined, 'Cantón'.tr, datos['sector']),
          const SizedBox(height: 4),
          BotonBorde(
            key: Key('revisar_${u['id']}'),
            compacto: true,
            texto: 'Revisar datos'.tr,
            icono: Icons.fact_check_outlined,
            color: colores.primary,
            alPulsar: () => alRevisar(u),
          ),
        ],
      ),
    );
  }
}
