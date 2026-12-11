import 'package:flutter/material.dart';

import '../data/entrega_ejemplo.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/repartidor/mapa_ruta.dart';
import 'cobro_entrega_screen.dart';
import 'welcome_screen.dart';
import '../l10n/traductor.dart';

/// Vista del repartidor con el pedido que lleva en este momento. Es una vista
/// de prueba con datos simulados: el reparto aún no existe en la API.
class RepartidorScreen extends StatefulWidget {
  const RepartidorScreen({
    super.key,
    this.entrega = entregaEjemplo,
    this.nombre,
  });

  static const ruta = '/repartidor';

  final EntregaSimulada entrega;

  /// Quien se acaba de registrar. Sin él se muestra el repartidor de ejemplo.
  final String? nombre;

  @override
  State<RepartidorScreen> createState() => _RepartidorScreenState();
}

class _RepartidorScreenState extends State<RepartidorScreen> {
  int _pestana = 0;
  bool _entregado = false;

  Future<void> _confirmarLlegada() async {
    final registrado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CobroEntregaScreen(entrega: widget.entrega),
      ),
    );
    if (registrado != true || !mounted) return;
    setState(() => _entregado = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Entrega completada y cobro registrado (simulado)'.tr),
      ),
    );
  }

  void _llamar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Llamada simulada a {0}. Aún no se guardan teléfonos.'.trCon([
            widget.entrega.cliente,
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // En computadora la flecha va en la esquina, como en las demás pantallas.
    final enEsquina =
        RielCatalogo.deComputadora(context) && Navigator.of(context).canPop();
    return Scaffold(
      appBar: enEsquina ? AppBar() : null,
      body: SafeArea(
        child: Centrado(
          ancho: 640,
          child: Column(
            children: [
              _Cabecera(entregado: _entregado, nombre: widget.nombre),
              const Divider(height: 1),
              Expanded(
                child: _pestana == 0
                    ? _pedidoActivo(context)
                    : _pestana == 3 && widget.nombre != null
                    ? const _Salir()
                    : const _Proximamente(),
              ),
              if (_pestana == 0 && !RielCatalogo.deComputadora(context))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: _acciones(context),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.local_shipping_outlined),
            selectedIcon: const Icon(Icons.local_shipping_rounded),
            label: 'Entregas'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_rounded),
            label: 'Ganancias'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_rounded),
            label: 'Historial'.tr,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: 'Perfil'.tr,
          ),
        ],
      ),
    );
  }

  /// Llamar al cliente y avisar que llegó.
  Widget _acciones(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            onPressed: _llamar,
            style: FilledButton.styleFrom(
              backgroundColor: colores.secondary,
              foregroundColor: colores.onSecondary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.call_rounded),
            label: Text('Llamar'.tr, style: const TextStyle(fontSize: 17)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _entregado ? null : _confirmarLlegada,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      _entregado ? 'Entregado'.tr : 'Confirmar llegada'.tr,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _entregado
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pedidoActivo(BuildContext context) {
    final entrega = widget.entrega;
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    TextStyle etiqueta() =>
        tema.bodyMedium!.copyWith(fontSize: 14, color: colores.secondary);
    TextStyle valor() => tema.bodyLarge!.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: colores.onSurface,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      children: [
        Text(
          _entregado ? 'Entrega completada'.tr : 'Entrega en progreso'.tr,
          style: tema.titleLarge!.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: colores.onSurface,
          ),
        ),
        Text('Pedido #{0}'.trCon([entrega.numero]), style: etiqueta()),
        const SizedBox(height: 12),
        Text('Finca de origen:'.tr, style: etiqueta()),
        Text(entrega.finca, style: valor()),
        const SizedBox(height: 8),
        Text('Destino:'.tr, style: etiqueta()),
        Text(entrega.destino, style: valor()),
        const SizedBox(height: 14),
        MapaRuta(distancia: entrega.distancia, minutos: entrega.minutos),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colores.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colores.outlineVariant, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cliente:'.tr, style: etiqueta()),
              Text(entrega.cliente, style: valor()),
              const SizedBox(height: 10),
              Text('Productos:'.tr, style: etiqueta()),
              for (final p in entrega.productos)
                Text(
                  p.texto,
                  style: tema.bodyLarge!.copyWith(
                    fontSize: 16,
                    color: colores.onSurface,
                  ),
                ),
              const SizedBox(height: 10),
              Text('Notas:'.tr, style: etiqueta()),
              Text(
                entrega.notas,
                style: tema.bodyLarge!.copyWith(
                  fontSize: 16,
                  color: colores.onSurface,
                ),
              ),
            ],
          ),
        ),
        // En computadora los botones siguen a la ficha; en el teléfono quedan
        // fijos abajo.
        if (RielCatalogo.deComputadora(context)) ...[
          const SizedBox(height: 16),
          _acciones(context),
        ],
        const SizedBox(height: 12),
        Text(
          'Vista de prueba con datos simulados.'.tr,
          textAlign: TextAlign.center,
          style: tema.bodySmall!.copyWith(color: colores.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Nombre de la app, estado del repartidor y su calificación.
class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.entregado, this.nombre});

  final bool entregado;
  final String? nombre;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final nombre = this.nombre ?? repartidorEjemplo.nombre;
    // Quien recién se registra todavía no tiene calificación.
    final nuevo = this.nombre != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (Navigator.of(context).canPop() &&
                        !RielCatalogo.deComputadora(context))
                      IconButton(
                        tooltip: 'Volver'.tr,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                        visualDensity: VisualDensity.compact,
                      ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Surca Repartidor'.tr,
                          maxLines: 1,
                          style: tema.titleMedium!.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: colores.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colores.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 8, color: colores.onPrimary),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          entregado ? 'Disponible'.tr : 'En ruta · Activo'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colores.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 22,
            backgroundColor: colores.primaryContainer,
            child: Text(
              nombre.substring(0, 1),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colores.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width < 420 ? 108 : 150,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tema.bodyLarge!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colores.onSurface,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      nuevo ? 'Nuevo'.tr : repartidorEjemplo.calificacion,
                      style: tema.bodyMedium!.copyWith(
                        color: colores.onSurface,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: colores.secondary,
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
}

/// Salida para quien entró desde su registro y no tiene a dónde regresar.
class _Salir extends StatelessWidget {
  const _Salir();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: OutlinedButton.icon(
        onPressed: () =>
            Navigator.of(context)
                .pushNamedAndRemoveUntil(WelcomeScreen.ruta, (_) => false),
        icon: const Icon(Icons.logout_rounded),
        label: Text('Salir'.tr),
      ),
    );
  }
}

class _Proximamente extends StatelessWidget {
  const _Proximamente();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Próximamente'.tr,
        style: Theme.of(context).textTheme.titleLarge!
            .copyWith(color: Theme.of(context).colorScheme.secondary),
      ),
    );
  }
}
