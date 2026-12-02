import 'package:flutter/material.dart';

import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import '../icono_alimento.dart';

/// Fila de pastillas para filtrar por categoría.
class FiltrosCategoria extends StatelessWidget {
  const FiltrosCategoria({
    super.key,
    required this.productos,
    required this.filtro,
  });

  final List<Producto> productos;
  final FiltroCatalogo filtro;

  @override
  Widget build(BuildContext context) {
    final soloFavoritos = filtro.soloFavoritos;
    // Solo se ofrecen las categorías que tienen productos, más la elegida.
    final categorias = [
      for (final c in Categoria.values)
        if (c == filtro.categoria || productos.any((p) => p.categoria == c)) c,
    ];
    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            PastillaFiltro(
              alimento: Alimento.carrito,
              texto: 'Todos',
              elegido:
                  !soloFavoritos &&
                  filtro.categoria == null &&
                  filtro.productor == null,
              alElegir: filtro.verTodo,
            ),
            if (soloFavoritos)
              PastillaFiltro(
                texto: 'Favoritos',
                elegido: true,
                alElegir: () {},
              ),
            for (final c in categorias)
              PastillaFiltro(
                alimento: iconoCategoria(c),
                texto: c.etiqueta,
                elegido: !soloFavoritos && filtro.categoria == c,
                alElegir: () => filtro.elegirCategoria(c),
              ),
          ],
        ),
      ),
    );
  }
}

/// Una pastilla del filtro. Sin [alimento] es la de favoritos.
class PastillaFiltro extends StatelessWidget {
  const PastillaFiltro({
    super.key,
    this.alimento,
    required this.texto,
    required this.elegido,
    required this.alElegir,
  });

  final Alimento? alimento;
  final String texto;
  final bool elegido;
  final VoidCallback alElegir;

  @override
  Widget build(BuildContext context) {
    final icono = alimento;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: FittedBox(
          child: icono == null
              ? Icon(
                  Icons.favorite_rounded,
                  color: elegido
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.secondary,
                )
              : IconoAlimento(
                  icono,
                  color: elegido
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.primary,
                ),
        ),
        label: Text(texto),
        selected: elegido,
        showCheckmark: false,
        onSelected: (_) => alElegir(),
        backgroundColor: Theme.of(context).colorScheme.surface,
        selectedColor: Theme.of(context).colorScheme.primary,
        labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: 15,
          color: elegido
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
        ),
        shape: const StadiumBorder(),
        side: BorderSide(
          color: elegido
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
          width: 1.5,
        ),
      ),
    );
  }
}
