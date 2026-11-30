import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../theme/app_theme.dart';
import 'icono_alimento.dart';

/// Todas las categorías en cuadros grandes. Al elegir una se ve en el catálogo.
class PestanaCategorias extends StatelessWidget {
  const PestanaCategorias({super.key, required this.alElegir});

  final ValueChanged<Categoria> alElegir;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 16),
          sliver: SliverToBoxAdapter(child: TituloPestana('Categorías')),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          sliver: SliverGrid.extent(
            maxCrossAxisExtent: 200,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              for (final categoria in Categoria.values)
                Material(
                  color: SurcaColors.blanco,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(
                      color: SurcaColors.borde,
                      width: 1.5,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => alElegir(categoria),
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
                                color: SurcaColors.verdeOscuro,
                                tamano: 52,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            categoria.etiqueta,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: SurcaColors.marron,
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
    style: const TextStyle(
      fontSize: 38,
      height: 1.1,
      fontWeight: FontWeight.w700,
      color: SurcaColors.marron,
    ),
  );
}
