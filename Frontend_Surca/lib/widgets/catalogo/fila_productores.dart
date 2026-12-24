import 'package:flutter/material.dart';

import '../../data/almacen_productores.dart';
import '../../data/calificaciones.dart';
import '../../l10n/textos.dart';
import '../../l10n/traductor.dart';
import '../../models/producto.dart';
import '../../tema/tema_app.dart';
import '../estrellas_productor.dart';

/// Fila de productores (fincas, haciendas y granjas). Al tocar uno se abre su
/// perfil con su origen y todo lo que vende.
class FilaProductores extends StatelessWidget {
  const FilaProductores({
    super.key,
    required this.productos,
    required this.alAbrirProductor,
    this.compacta = false,
    this.amplia = false,
    this.accion,
  });

  /// En computadora, lo que va a la derecha del título (el orden).
  final Widget? accion;

  final List<Producto> productos;

  /// Abre el perfil del productor con ese nombre.
  final ValueChanged<String> alAbrirProductor;

  /// Una sola fila baja, con el nombre al lado del círculo.
  final bool compacta;

  /// Tarjetas grandes en varias líneas, para ventanas de computadora.
  final bool amplia;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    // Cada productor una sola vez, con cuántos productos tiene.
    final cantidades = <String, int>{};
    for (final p in productos) {
      cantidades[p.productor] = (cantidades[p.productor] ?? 0) + 1;
    }
    if (cantidades.isEmpty) return const SizedBox.shrink();
    if (compacta) {
      return _FilaCompacta(
        cantidades: cantidades,
        alAbrirProductor: alAbrirProductor,
      );
    }
    if (amplia) return _destacados(context, cantidades);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  context.textos.productores,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: colores.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        ListenableBuilder(
          listenable: Calificaciones.instancia,
          // El alto crece con la letra para que el nombre quepa en dos líneas,
          // y deja sitio a la estrella si alguien ya opinó.
          builder: (context, lista) => SizedBox(
            height:
                66 +
                MediaQuery.textScalerOf(context).scale(30) +
                (Calificaciones.instancia.hayAlguna
                    ? MediaQuery.textScalerOf(context).scale(22)
                    : 0),
            child: lista,
          ),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: cantidades.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final nombre = cantidades.keys.elementAt(i);
              return _Productor(
                nombre: nombre,
                cantidad: cantidades[nombre]!,
                alTocar: () => alAbrirProductor(nombre),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  /// En computadora: título y las tarjetas en línea.
  Widget _destacados(BuildContext context, Map<String, int> cantidades) {
    final colores = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Productores destacados'.tr,
                    style: TextStyle(
                      fontFamily: 'NotoSerif',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
                    ),
                  ),
                  Text(
                    'Directo de fincas locales'.tr,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontSize: 14,
                      color: colores.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            ?accion,
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, espacio) {
            // Cajas compactas: no se estiran para llenar la línea.
            final ancho = espacio.maxWidth < 360 ? espacio.maxWidth : 360.0;
            return Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                for (final nombre in cantidades.keys)
                  SizedBox(
                    width: ancho,
                    child: _TarjetaProductor(
                      nombre: nombre,
                      cantidad: cantidades[nombre]!,
                      // Solo para saber si es un local de muestra.
                      muestra: productos.firstWhere(
                        (p) => p.productor == nombre,
                      ),
                      alTocar: () => alAbrirProductor(nombre),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Productor en computadora: foto de perfil, nombre y de dónde es. Toda la
/// tarjeta lleva a su perfil.
class _TarjetaProductor extends StatelessWidget {
  const _TarjetaProductor({
    required this.nombre,
    required this.cantidad,
    required this.muestra,
    required this.alTocar,
  });

  final String nombre;
  final int cantidad;
  final Producto muestra;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final claro = colores.brightness == Brightness.light;
    // Sin el "Parroquia" del inicio, para que quepa en una línea.
    final perfil = AlmacenProductores.instancia.paraMostrar(nombre, [muestra]);
    final origen = perfil?.origen.replaceFirst('Parroquia ', '');
    final productos = context.textos.numeroProductos(cantidad);
    final borde = BorderRadius.circular(14);
    return Semantics(
      button: true,
      label: context.textos.productorConProductos(nombre, cantidad),
      excludeSemantics: true,
      onTap: alTocar,
      child: Material(
        color: colores.surfaceContainerLow,
        elevation: 1,
        shadowColor: ColoresMarca.sombraSuave,
        shape: RoundedRectangleBorder(
          borderRadius: borde,
          side: BorderSide(
            color: claro ? ColoresMarca.dorado : colores.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: alTocar,
          borderRadius: borde,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
            child: Row(
              children: [
                // Los productores aún no muestran foto propia: va la de
                // perfil por defecto.
                CircleAvatar(
                  radius: 18,
                  backgroundColor: colores.primaryContainer.withValues(
                    alpha: 0.6,
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 23,
                    color: colores.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: texto.titleMedium!.copyWith(
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: colores.primary,
                        ),
                      ),
                      Text(
                        origen == null || origen.isEmpty
                            ? productos
                            : '$origen • $productos',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: texto.bodyMedium!.copyWith(
                          fontSize: 12,
                          height: 1.3,
                          color: colores.onSurface.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // El promedio de estrellas, si alguien ya opinó.
                PromedioProductor(nombre, tamano: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Productor extends StatelessWidget {
  const _Productor({
    required this.nombre,
    required this.cantidad,
    required this.alTocar,
  });

  final String nombre;
  final int cantidad;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: context.textos.productorConProductos(nombre, cantidad),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 84,
          child: Column(
            children: [
              // Al elegirlo se dibuja un anillo alrededor del círculo.
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0x00000000),
                    width: 2.5,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colores.primaryContainer.withValues(alpha: 0.55),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    size: 26,
                    color: colores.primary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: texto.bodyMedium!.copyWith(
                  fontSize: 12,
                  height: 1.15,
                  fontWeight: FontWeight.w500,
                  color: colores.onSurface,
                ),
              ),
              PromedioProductor(nombre, tamano: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// Acostado no hay alto para círculos grandes: cada productor es una píldora.
class _FilaCompacta extends StatelessWidget {
  const _FilaCompacta({
    required this.cantidades,
    required this.alAbrirProductor,
  });

  final Map<String, int> cantidades;
  final ValueChanged<String> alAbrirProductor;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return SizedBox(
      height: 52 + MediaQuery.textScalerOf(context).scale(0),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cantidades.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final nombre = cantidades.keys.elementAt(i);
          return Semantics(
            button: true,
            label: context.textos.productorConProductos(
              nombre,
              cantidades[nombre]!,
            ),
            child: ActionChip(
              avatar: Icon(Icons.agriculture_rounded, color: colores.primary),
              label: Text(nombre),
              onPressed: () => alAbrirProductor(nombre),
              backgroundColor: colores.surfaceContainerLow,
              labelStyle: TextStyle(fontSize: 15, color: colores.onSurface),
              shape: const StadiumBorder(),
              side: BorderSide(color: colores.outlineVariant, width: 1.5),
            ),
          );
        },
      ),
    );
  }
}
