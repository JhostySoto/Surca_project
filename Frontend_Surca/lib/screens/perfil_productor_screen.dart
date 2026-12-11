import 'package:flutter/material.dart';

import '../data/almacen_productores.dart';
import '../data/api_simulada.dart';
import '../models/perfil_productor.dart';
import '../models/producto.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/carga_datos.dart';
import '../widgets/catalogo/cuadricula_productos.dart';
import '../l10n/traductor.dart';

/// Perfil de un productor para el comprador: quién es, de dónde vienen sus
/// productos y todo lo que vende.
class PerfilProductorScreen extends StatelessWidget {
  const PerfilProductorScreen({
    super.key,
    required this.nombre,
    required this.api,
    required this.favoritos,
    required this.alAbrir,
    required this.alAgregar,
  });

  /// Nombre del local, igual al que llevan sus productos.
  final String nombre;
  final ApiSimulada api;
  final ValueNotifier<Set<String>> favoritos;
  final ValueChanged<Producto> alAbrir;
  final ValueChanged<Producto> alAgregar;

  Future<List<Producto>> _cargar() async => [
    for (final p in await api.obtenerProductos())
      if (p.productor == nombre) p,
  ];

  @override
  Widget build(BuildContext context) {
    final perfil = AlmacenProductores.instancia.porNombre(nombre);
    return Scaffold(
      appBar: AppBar(title: Text('Productor'.tr)),
      body: AnchoMaximo(
        child: CargaDatos<List<Producto>>(
          cargar: _cargar,
          // Aunque no tenga productos se muestra su perfil.
          estaVacio: (_) => false,
          textoCarga: 'Cargando el perfil…'.tr,
          tituloVacio: '',
          textoVacio: '',
          conDatos: (context, productos) => ListenableBuilder(
            listenable: favoritos,
            builder: (context, _) => CuadriculaProductos(
              productos: productos,
              favoritos: favoritos.value,
              disponibles: api.disponibles,
              alAbrir: alAbrir,
              alAgregar: alAgregar,
              encabezado: _Datos(
                nombre: nombre,
                perfil: perfil,
                cantidad: productos.length,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Datos extends StatelessWidget {
  const _Datos({
    required this.nombre,
    required this.perfil,
    required this.cantidad,
  });

  final String nombre;
  final PerfilProductor? perfil;
  final int cantidad;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final datos = perfil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colores.surfaceContainerLow,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colores.outlineVariant, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colores.primaryContainer,
                    child: Icon(
                      Icons.storefront_rounded,
                      size: 28,
                      color: colores.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombre,
                          style: tema.titleLarge!.copyWith(
                            fontFamily: 'NotoSerif',
                            fontWeight: FontWeight.w700,
                            color: colores.primary,
                          ),
                        ),
                        if (datos != null)
                          Text(
                            datos.tipo.tr,
                            style: tema.bodyMedium!.copyWith(
                              color: colores.secondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (datos != null) ...[
                const SizedBox(height: 14),
                _Linea(
                  icono: Icons.location_on_outlined,
                  etiqueta: 'Origen'.tr,
                  texto: datos.origen,
                ),
                if (datos.telefono.isNotEmpty)
                  _Linea(
                    icono: Icons.phone_outlined,
                    etiqueta: 'Contacto'.tr,
                    texto: datos.telefono,
                  ),
                if (datos.historia.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    datos.historia,
                    style: tema.bodyLarge!.copyWith(height: 1.35),
                  ),
                ],
                if (datos.esSimulado) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Datos de ejemplo (simulados)'.tr,
                    style: tema.bodySmall!.copyWith(color: colores.secondary),
                  ),
                ],
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 12),
          child: Text(
            cantidad == 0 ? 'Aún no publica productos'.tr : 'Lo que vende'.tr,
            style: tema.titleMedium!.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: colores.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea({
    required this.icono,
    required this.etiqueta,
    required this.texto,
  });

  final IconData icono;
  final String etiqueta;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 22, color: colores.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$etiqueta: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: texto),
                ],
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
