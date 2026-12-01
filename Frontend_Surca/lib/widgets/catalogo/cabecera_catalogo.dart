import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../models/filtro_catalogo.dart';
import '../pestana_categorias.dart';

/// Título del catálogo con los accesos a favoritos y al carrito.
class CabeceraCatalogo extends StatelessWidget {
  const CabeceraCatalogo({
    super.key,
    required this.filtro,
    required this.carrito,
    required this.alVerFavoritos,
    required this.alVerCarrito,
  });

  final FiltroCatalogo filtro;
  final Carrito carrito;
  final VoidCallback alVerFavoritos;
  final VoidCallback alVerCarrito;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fresco de Loja',
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontSize: 17,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                TituloPestana('Catálogo'),
              ],
            ),
          ),
          BotonFavoritos(filtro: filtro, alVerFavoritos: alVerFavoritos),
          BotonCarrito(carrito: carrito, alPulsar: alVerCarrito),
        ],
      ),
    );
  }
}

/// Corazón de la cabecera: alterna entre favoritos y todos los productos.
class BotonFavoritos extends StatelessWidget {
  const BotonFavoritos({
    super.key,
    required this.filtro,
    required this.alVerFavoritos,
  });

  final FiltroCatalogo filtro;
  final VoidCallback alVerFavoritos;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: filtro,
      builder: (context, _) => IconButton(
        tooltip: filtro.soloFavoritos ? 'Ver todos' : 'Mis favoritos',
        iconSize: 30,
        color: Theme.of(context).colorScheme.secondary,
        onPressed: filtro.soloFavoritos
            ? filtro.quitarFavoritos
            : alVerFavoritos,
        icon: Icon(
          filtro.soloFavoritos
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
        ),
      ),
    );
  }
}

/// Carrito con el número de unidades. Es lo único que escucha al carrito.
class BotonCarrito extends StatelessWidget {
  const BotonCarrito({
    super.key,
    required this.carrito,
    required this.alPulsar,
  });

  final Carrito carrito;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: carrito,
      builder: (context, _) => IconButton(
        tooltip: 'Mi carrito',
        iconSize: 30,
        color: Theme.of(context).colorScheme.secondary,
        onPressed: alPulsar,
        icon: Badge(
          isLabelVisible: !carrito.vacio,
          label: Text('${carrito.unidades}'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}
