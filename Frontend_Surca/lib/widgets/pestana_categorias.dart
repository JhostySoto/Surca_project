import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../l10n/textos.dart';
import '../models/producto.dart';
import 'amplio/categorias_amplias.dart';
import 'catalogo/riel_catalogo.dart';
import 'icono_alimento.dart';
import 'productor/encabezado_productor.dart';

/// Categorías en cuadros grandes. Primero se ven seis y el resto con
/// "Mostrar todo". Al elegir una se ve en el catálogo.
class PestanaCategorias extends StatefulWidget {
  const PestanaCategorias({super.key, required this.alElegir, this.api});

  /// Para contar los productos de cada categoría en computadora.
  final ApiSimulada? api;

  final ValueChanged<Categoria> alElegir;

  /// Las que se ven al entrar.
  static const principales = [
    Categoria.hortalizas,
    Categoria.tuberculos,
    Categoria.frutas,
    Categoria.cereales,
    Categoria.lacteos,
    Categoria.huevos,
  ];

  @override
  State<PestanaCategorias> createState() => _PestanaCategoriasState();
}

class _PestanaCategoriasState extends State<PestanaCategorias> {
  bool _todas = false;

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    if (api != null && RielCatalogo.deComputadora(context)) {
      return CategoriasAmplias(api: api, alElegir: widget.alElegir);
    }
    final visibles = [
      ...PestanaCategorias.principales,
      if (_todas)
        ...Categoria.ofrecidas.where(
          (c) => !PestanaCategorias.principales.contains(c),
        ),
    ];
    // El título queda fijo sobre el paisaje y los cuadros pasan por debajo.
    // Con el teléfono acostado no hay alto para eso y se desplaza con ellos.
    final fijo = MediaQuery.sizeOf(context).height >= 500;
    final encabezado = EncabezadoProductor(
      titulo: context.textos.seccionCategorias,
    );
    final lista = CustomScrollView(
      slivers: [
        if (!fijo) SliverToBoxAdapter(child: encabezado),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          sliver: SliverGrid.extent(
            maxCrossAxisExtent: 200,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              for (final categoria in visibles)
                Material(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      width: 1.5,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => widget.alElegir(categoria),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Se achica si la letra grande no deja espacio.
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: IconoAlimento(
                                iconoCategoria(categoria),
                                color: Theme.of(context).colorScheme.primary,
                                tamano: 52,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.textos.categoria(categoria),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondary,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          sliver: SliverToBoxAdapter(
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _todas = !_todas),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerLow,
              ),
              icon: Icon(
                _todas ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              ),
              label: Text(
                _todas
                    ? context.textos.mostrarMenos
                    : context.textos.mostrarTodo,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    if (!fijo) return lista;
    return Column(
      children: [
        encabezado,
        Expanded(child: lista),
      ],
    );
  }
}

/// Título grande de cada sección.
class TituloPestana extends StatelessWidget {
  const TituloPestana(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: Theme.of(context).textTheme.headlineLarge!.copyWith(
      fontSize: 38,
      height: 1.1,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.secondary,
    ),
  );
}
