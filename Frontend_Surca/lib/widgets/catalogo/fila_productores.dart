import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../models/producto.dart';

/// Fila de productores (fincas, haciendas y granjas). Al tocar uno se abre su
/// perfil con su origen y todo lo que vende.
class FilaProductores extends StatelessWidget {
  const FilaProductores({
    super.key,
    required this.productos,
    required this.alAbrirProductor,
    this.compacta = false,
    this.amplia = false,
  });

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
        if (amplia)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (i, nombre) in cantidades.keys.indexed)
                  _TarjetaProductor(
                    nombre: nombre,
                    cantidad: cantidades[nombre]!,
                    icono: _iconos[i % _iconos.length],
                    alTocar: () => alAbrirProductor(nombre),
                  ),
              ],
            ),
          )
        else
          SizedBox(
            // El alto crece con la letra para que el nombre quepa en dos líneas.
            height: 66 + MediaQuery.textScalerOf(context).scale(30),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cantidades.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final nombre = cantidades.keys.elementAt(i);
                return _Productor(
                  nombre: nombre,
                  cantidad: cantidades[nombre]!,
                  icono: _iconos[i % _iconos.length],
                  alTocar: () => alAbrirProductor(nombre),
                );
              },
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Productor en computadora: ícono grande, nombre y cuántos productos tiene.
class _TarjetaProductor extends StatelessWidget {
  const _TarjetaProductor({
    required this.nombre,
    required this.cantidad,
    required this.icono,
    required this.alTocar,
  });

  final String nombre;
  final int cantidad;
  final IconData icono;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: context.textos.productorConProductos(nombre, cantidad),
      excludeSemantics: true,
      onTap: alTocar,
      child: Material(
        color: colores.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colores.outlineVariant, width: 1.5),
        ),
        child: InkWell(
          onTap: alTocar,
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 260, maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colores.primaryContainer.withValues(
                      alpha: 0.55,
                    ),
                    child: Icon(icono, size: 30, color: colores.primary),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombre,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: texto.titleMedium!.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: colores.onSurface,
                          ),
                        ),
                        Text(
                          context.textos.numeroProductos(cantidad),
                          style: texto.bodyMedium!.copyWith(
                            fontSize: 14,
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
    );
  }
}

/// Íconos que se reparten entre los productores.
const _iconos = [
  Icons.agriculture_rounded,
  Icons.landscape_rounded,
  Icons.eco_rounded,
];

class _Productor extends StatelessWidget {
  const _Productor({
    required this.nombre,
    required this.cantidad,
    required this.icono,
    required this.alTocar,
  });

  final String nombre;
  final int cantidad;
  final IconData icono;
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
                  child: Icon(icono, size: 22, color: colores.primary),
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
