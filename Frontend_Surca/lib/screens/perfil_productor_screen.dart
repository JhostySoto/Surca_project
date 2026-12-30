import 'package:flutter/material.dart';

import '../data/almacen_productores.dart';
import '../data/api_simulada.dart';
import '../l10n/traductor.dart';
import '../models/perfil_productor.dart';
import '../models/producto.dart';
import '../widgets/carga_datos.dart';
import '../widgets/catalogo/cuadricula_productos.dart';
import '../widgets/catalogo/fondo_catalogo.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/estrellas_productor.dart';

/// Perfil de un productor para el comprador: quién es, lo que contó de su local
/// y todo lo que vende.
class PerfilProductorScreen extends StatelessWidget {
  const PerfilProductorScreen({
    super.key,
    required this.nombre,
    required this.api,
    required this.favoritos,
    required this.alAbrir,
    required this.alAgregar,
    this.barra,
  });

  /// Nombre del local, igual al que llevan sus productos.
  final String nombre;
  final ApiSimulada api;
  final ValueNotifier<Set<String>> favoritos;
  final ValueChanged<Producto> alAbrir;
  final ValueChanged<Producto> alAgregar;

  /// Solo en computadora: la barra de arriba del catálogo. Recibe cómo salir de
  /// esta pantalla antes de ir a otra parte.
  final Widget Function(void Function(VoidCallback destino) salir)? barra;

  Future<List<Producto>> _cargar() async => [
    for (final p in await api.obtenerProductos())
      if (p.productor == nombre) p,
  ];

  @override
  Widget build(BuildContext context) {
    final arriba = barra != null && RielCatalogo.deComputadora(context);
    final cuerpo = CargaDatos<List<Producto>>(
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
            perfil: AlmacenProductores.instancia.paraMostrar(nombre, productos),
            cantidad: productos.length,
            conVolver: arriba,
          ),
        ),
      ),
    );
    return Scaffold(
      appBar: arriba ? null : AppBar(title: Text('Productor'.tr)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (arriba)
              barra!((destino) {
                Navigator.of(context).pop();
                destino();
              }),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: cuerpo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Portada con el nombre, lo que contó de su local y sus datos.
class _Datos extends StatelessWidget {
  const _Datos({
    required this.nombre,
    required this.perfil,
    required this.cantidad,
    required this.conVolver,
  });

  final String nombre;
  final PerfilProductor? perfil;
  final int cantidad;

  /// Con la barra del catálogo arriba, la flecha va aquí.
  final bool conVolver;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final datos = perfil;
    final historia = (datos?.historia ?? '').tr;
    final telefono = datos?.telefono ?? '';
    final angosto = MediaQuery.sizeOf(context).width < 600;

    final sobre = _Caja(
      titulo: 'Sobre el local'.tr,
      icono: Icons.eco_rounded,
      hijos: [
        Text(
          datos == null
              ? 'Este productor todavía no ha llenado los datos de su local.'.tr
              : historia.isEmpty
              ? 'Todavía no ha contado la historia de su local.'.tr
              : historia,
          style: angosto
              ? Theme.of(context).textTheme.bodyMedium!
                    .copyWith(fontSize: 12, height: 1.45)
              : Theme.of(context).textTheme.bodyLarge!.copyWith(height: 1.45),
        ),
      ],
    );
    final ficha = _Caja(
      titulo: 'Datos del local'.tr,
      icono: Icons.storefront_rounded,
      hijos: [
        if (datos != null) ...[
          _Linea(
            icono: Icons.location_on_outlined,
            etiqueta: 'Lugar'.tr,
            texto: datos.origen,
          ),
          _Linea(
            icono: Icons.agriculture_outlined,
            etiqueta: 'Tipo'.tr,
            texto: datos.tipo.tr,
          ),
          _Linea(
            icono: Icons.phone_outlined,
            etiqueta: 'Contacto'.tr,
            texto: telefono.isEmpty ? 'Sin teléfono registrado'.tr : telefono,
          ),
        ],
        _Linea(
          icono: Icons.shopping_basket_outlined,
          etiqueta: 'Productos publicados'.tr,
          texto: '$cantidad',
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (conVolver)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                const BackButton(),
                Text(
                  'Productor'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        _Portada(nombre: nombre, perfil: datos),
        const SizedBox(height: 14),
        // En el teléfono la información se abre con un botón, para llegar antes
        // a los productos.
        if (angosto)
          FilledButton.tonalIcon(
            key: const Key('ver_local'),
            onPressed: () => _verLocal(context, sobre, ficha),
            icon: const Icon(Icons.info_outline_rounded, size: 18),
            label: Text('Ver información del local'.tr),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              textStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: sobre),
                const SizedBox(width: 14),
                Expanded(flex: 2, child: ficha),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(
            cantidad == 0 ? 'Aún no publica productos'.tr : 'Lo que vende'.tr,
            style: TextStyle(
              fontFamily: 'NotoSerif',
              fontSize: MediaQuery.sizeOf(context).width < 600 ? 17 : 21,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Ventana que sube desde abajo con la historia y los datos del local.
void _verLocal(BuildContext context, Widget sobre, Widget ficha) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [sobre, const SizedBox(height: 12), ficha],
      ),
    ),
  );
}

/// Franja de campo con la foto de perfil por defecto y el nombre.
class _Portada extends StatelessWidget {
  const _Portada({required this.nombre, required this.perfil});

  final String nombre;
  final PerfilProductor? perfil;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final datos = perfil;
    final angosto = MediaQuery.sizeOf(context).width < 600;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: _decoracion(colores),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // En el teléfono la franja es baja, para llegar antes a los productos.
          SizedBox(height: angosto ? 52 : 96, child: const FondoCatalogo()),
          Padding(
            padding: angosto
                ? const EdgeInsets.fromLTRB(14, 10, 14, 12)
                : const EdgeInsets.fromLTRB(20, 14, 20, 18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: angosto ? 26 : 36,
                  backgroundColor: colores.primaryContainer,
                  child: Icon(
                    Icons.person_rounded,
                    size: angosto ? 33 : 46,
                    color: colores.onPrimaryContainer,
                  ),
                ),
                SizedBox(width: angosto ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        style: TextStyle(
                          fontFamily: 'NotoSerif',
                          fontSize: angosto ? 17 : 26,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: colores.primary,
                        ),
                      ),
                      if (datos != null)
                        Text(
                          datos.tipo.tr,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(
                                color: colores.secondary,
                                fontSize: angosto ? 11.5 : null,
                              ),
                        ),
                      PromedioProductor(nombre, conTotal: true),
                      if (datos?.esSimulado ?? false)
                        Text(
                          'Datos de ejemplo (simulados)'.tr,
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(
                                color: colores.secondary,
                                fontSize: angosto ? 10.5 : null,
                              ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _decoracion(ColorScheme colores) => BoxDecoration(
  color: colores.surfaceContainerLow,
  borderRadius: BorderRadius.circular(18),
  border: Border.all(color: colores.outlineVariant, width: 1.5),
);

class _Caja extends StatelessWidget {
  const _Caja({required this.titulo, required this.icono, required this.hijos});

  final String titulo;
  final IconData icono;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final angosto = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.all(angosto ? 12 : 18),
      decoration: _decoracion(colores),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, size: angosto ? 17 : 20, color: colores.primary),
              SizedBox(width: angosto ? 6 : 8),
              Expanded(
                child: Text(
                  titulo,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: angosto ? 12.5 : 17,
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...hijos,
        ],
      ),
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
    final angosto = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: EdgeInsets.only(bottom: angosto ? 10 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: angosto ? 16 : 20, color: colores.secondary),
          SizedBox(width: angosto ? 6 : 8),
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
              style: angosto
                  ? Theme.of(context).textTheme.bodyMedium!
                        .copyWith(fontSize: 12, height: 1.35)
                  : Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
