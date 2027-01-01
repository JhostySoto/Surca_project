import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../data/entrega_ejemplo.dart';
import '../../data/servicio_cuentas.dart';
import '../../l10n/traductor.dart';
import '../boton_salir.dart';
import 'colores_reparto.dart';
import 'perfil_repartidor.dart';
import 'vehiculo_repartidor.dart';

/// Perfil del repartidor en el teléfono: quién es, su resumen de hoy, sus datos
/// y su vehículo. La foto y los datos se editan con el lápiz de la foto.
class PerfilTelefono extends StatelessWidget {
  const PerfilTelefono({
    super.key,
    required this.cuenta,
    required this.calificacion,
    required this.hoy,
    required this.enCurso,
    this.real = false,
  });

  final String cuenta;
  final String calificacion;
  final List<EntregaHecha> hoy;
  final bool enCurso;

  /// Con pedidos de la base no se muestran cifras de ejemplo.
  final bool real;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      AlmacenRepartidor.cambios,
      AlmacenVehiculo.cambios,
    ]),
    builder: (context, _) {
      final datos = AlmacenRepartidor.de(cuenta);
      final vehiculo = AlmacenVehiculo.de(cuenta);
      final correo = ServicioCuentas.instancia.usuarioActual?.correo ?? '';
      final ganado = hoy.fold(0, (suma, e) => suma + e.envioCentavos);
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ficha(context, datos, vehiculo),
          _titulo(context, 'Resumen de hoy'.tr),
          _par(
            _cifra(context, dinero(ganado), 'Ganado hoy'.tr, ''),
            _cifra(
              context,
              '${hoy.length}',
              'Entregas hoy'.tr,
              enCurso ? '1 en curso'.tr : 'Ninguna en curso'.tr,
            ),
          ),
          const SizedBox(height: 10),
          if (!real)
            _par(
              _cifra(
                context,
                resumenEjemplo.enLinea,
                'Tiempo en línea'.tr,
                'Simulado'.tr,
              ),
              _cifra(
                context,
                resumenEjemplo.recorrido,
                'Recorrido'.tr,
                'Simulado'.tr,
              ),
            ),
          _titulo(context, 'Mis datos'.tr),
          _caja(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Información de cuenta'.tr,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                _dato(
                  context,
                  Icons.person_outline_rounded,
                  'Nombre'.tr,
                  datos.nombre,
                ),
                _dato(
                  context,
                  Icons.phone_outlined,
                  'Celular'.tr,
                  datos.celular,
                ),
                _dato(context, Icons.mail_outline_rounded, 'Correo'.tr, correo),
                _dato(
                  context,
                  Icons.location_on_outlined,
                  'Sector'.tr,
                  datos.sector,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _cajaVehiculo(context, vehiculo),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => EditarVehiculo.abrir(context, cuenta),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.two_wheeler_rounded),
            label: Text('Datos del vehículo'.tr),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => salirDeLaCuenta(context),
            style: TextButton.styleFrom(
              foregroundColor: tonoRojo(context).letra,
              minimumSize: const Size.fromHeight(46),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: Text('Cerrar sesión'.tr),
          ),
        ],
      );
    },
  );

  Widget _caja(BuildContext context, Widget child) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: child,
    );
  }

  Widget _ficha(
    BuildContext context,
    DatosRepartidor datos,
    Vehiculo vehiculo,
  ) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final amarillo = tonoAmarillo(context);
    Widget etiqueta(IconData icono, String texto, Color fondo, Color letra) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: fondo,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, size: 14, color: letra),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  texto,
                  style: TextStyle(fontSize: 12, color: letra),
                ),
              ),
            ],
          ),
        );
    return _caja(
      context,
      Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AvatarRepartidor(
                nombre: datos.nombre,
                foto: datos.foto,
                radio: 40,
              ),
              Positioned(
                right: -6,
                bottom: -6,
                child: IconButton.filled(
                  tooltip: 'Editar perfil'.tr,
                  onPressed: () =>
                      EditarPerfilRepartidor.abrir(context, cuenta),
                  iconSize: 16,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  datos.nombre,
                  style: tema.titleLarge!.copyWith(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: colores.primary,
                  ),
                ),
                Text(
                  'Repartidor • Loja, Ecuador'.tr,
                  style: tema.bodyMedium!.copyWith(
                    color: colores.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    etiqueta(
                      Icons.star_rounded,
                      calificacion,
                      amarillo.fondo,
                      amarillo.letra,
                    ),
                    etiqueta(
                      Icons.two_wheeler_rounded,
                      vehiculo.tipo.isEmpty ? 'Sin vehículo'.tr : vehiculo.tipo,
                      colores.surfaceContainerHighest,
                      colores.onSurface,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _titulo(BuildContext context, String texto) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(
      texto,
      style: Theme.of(context).textTheme.titleMedium!.copyWith(
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );

  Widget _par(Widget a, Widget b) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: a),
        const SizedBox(width: 10),
        Expanded(child: b),
      ],
    ),
  );

  Widget _cifra(
    BuildContext context,
    String valor,
    String titulo,
    String nota,
  ) {
    final colores = Theme.of(context).colorScheme;
    final tenue = TextStyle(fontSize: 12, color: colores.onSurfaceVariant);
    return _caja(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valor,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: colores.primary,
            ),
          ),
          Text(titulo, style: TextStyle(color: colores.onSurface)),
          if (nota.isNotEmpty) Text(nota, style: tenue),
        ],
      ),
    );
  }

  Widget _dato(
    BuildContext context,
    IconData icono,
    String titulo,
    String valor,
  ) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icono, size: 19, color: colores.primary),
          const SizedBox(width: 10),
          Text(titulo, style: TextStyle(color: colores.onSurfaceVariant)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              valor.isEmpty ? 'Sin registrar'.tr : valor,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: valor.isEmpty
                    ? colores.onSurfaceVariant
                    : colores.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cajaVehiculo(BuildContext context, Vehiculo v) {
    final colores = Theme.of(context).colorScheme;
    Widget columna(String titulo, String valor) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: TextStyle(fontSize: 12, color: colores.onSurfaceVariant),
          ),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
    return _caja(
      context,
      Row(
        children: [
          Icon(Icons.two_wheeler_rounded, size: 28, color: colores.primary),
          const SizedBox(width: 12),
          columna(
            v.cilindraje.isEmpty ? 'Vehículo'.tr : v.cilindraje,
            v.tipo.isEmpty ? 'Sin registrar'.tr : v.tipo,
          ),
          columna('Placa'.tr, v.placa.isEmpty ? '—' : v.placa),
          columna('Estado'.tr, 'Sin verificar'.tr),
        ],
      ),
    );
  }
}
