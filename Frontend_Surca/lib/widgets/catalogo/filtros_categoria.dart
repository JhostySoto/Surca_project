import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../models/filtro_catalogo.dart';
import '../../models/producto.dart';
import '../icono_alimento.dart';
import 'filtros_centrados.dart';

/// Pastillas para filtrar por categoría: en una fila que se desliza o, con
/// [centrados], las de computadora, con un botón "Más".
class FiltrosCategoria extends StatelessWidget {
  const FiltrosCategoria({
    super.key,
    required this.productos,
    required this.filtro,
    this.centrados = false,
  });

  final List<Producto> productos;
  final FiltroCatalogo filtro;
  final bool centrados;

  @override
  Widget build(BuildContext context) {
    final soloFavoritos = filtro.soloFavoritos;
    // Se ofrecen todas; primero las que tienen productos.
    bool conProductos(Categoria c) => productos.any((p) => p.categoria == c);
    final categorias = [
      ...Categoria.ofrecidas.where(conProductos),
      ...Categoria.ofrecidas.where((c) => !conProductos(c)),
    ];
    if (centrados) {
      return FiltrosCentrados(categorias: categorias, filtro: filtro);
    }
    final pastillas = <Widget>[
      PastillaFiltro(
        // No es un carrito, para no confundirlo con el botón de arriba.
        icono: Icons.grid_view_rounded,
        texto: context.textos.filtroTodos,
        elegido:
            !soloFavoritos &&
            filtro.categoria == null &&
            filtro.productor == null,
        alElegir: filtro.verTodo,
      ),
      if (soloFavoritos)
        PastillaFiltro(
          icono: Icons.favorite_rounded,
          texto: context.textos.filtroFavoritos,
          elegido: true,
          alElegir: () {},
        ),
      for (final c in categorias)
        PastillaFiltro(
          alimento: iconoCategoria(c),
          texto: context.textos.categoria(c),
          elegido: !soloFavoritos && filtro.categoria == c,
          alElegir: () => filtro.elegirCategoria(c),
        ),
    ];
    return SizedBox(
      height: 48,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(children: pastillas),
      ),
    );
  }
}

/// Una pastilla del filtro, con un dibujo de alimento o un [icono].
class PastillaFiltro extends StatelessWidget {
  const PastillaFiltro({
    super.key,
    this.alimento,
    this.icono,
    required this.texto,
    required this.elegido,
    required this.alElegir,
  });

  final Alimento? alimento;
  final IconData? icono;
  final String texto;
  final bool elegido;
  final VoidCallback alElegir;

  @override
  Widget build(BuildContext context) {
    final dibujo = alimento;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: FittedBox(
          child: dibujo == null
              ? Icon(
                  icono,
                  color: elegido
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.secondary,
                )
              : IconoAlimento(
                  dibujo,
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
