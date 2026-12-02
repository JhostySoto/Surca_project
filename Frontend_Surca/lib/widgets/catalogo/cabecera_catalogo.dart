import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../data/servicio_cuentas.dart';
import '../../models/filtro_catalogo.dart';

/// Saludo con el nombre de la persona y los accesos a favoritos y al carrito.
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
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    // Solo el primer nombre, para que quepa en una línea.
    final nombre = ServicioCuentas.instancia.usuarioActual?.nombre
        .trim()
        .split(' ')
        .first;
    // Cada línea se achica por separado si no cabe junto a los botones.
    final saludo = nombre == null || nombre.isEmpty
        ? ['Bienvenido']
        : ['Bienvenido,', nombre];
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final linea in saludo)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      linea,
                      maxLines: 1,
                      style: texto.headlineMedium!.copyWith(
                        fontFamily: 'NotoSerif',
                        fontSize: 30,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        color: colores.primary,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 22,
                      color: colores.secondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Fresco de Loja',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: texto.bodyLarge!.copyWith(
                          fontSize: 18,
                          color: colores.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BotonFavoritos(filtro: filtro, alVerFavoritos: alVerFavoritos),
          const SizedBox(width: 10),
          BotonCarrito(carrito: carrito, alPulsar: alVerCarrito),
        ],
      ),
    );
  }
}

/// Botón cuadrado de bordes redondeados de la cabecera.
ButtonStyle _estiloCuadrado(ColorScheme colores) => IconButton.styleFrom(
  backgroundColor: colores.surfaceContainerLow,
  foregroundColor: colores.secondary,
  fixedSize: const Size(50, 50),
  side: BorderSide(color: colores.outlineVariant, width: 1.5),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
);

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
    final colores = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: filtro,
      builder: (context, _) => IconButton(
        tooltip: filtro.soloFavoritos ? 'Ver todos' : 'Mis favoritos',
        iconSize: 26,
        style: _estiloCuadrado(colores),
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
    final colores = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: carrito,
      builder: (context, _) => IconButton(
        tooltip: 'Mi carrito',
        iconSize: 26,
        style: _estiloCuadrado(colores),
        onPressed: alPulsar,
        icon: Badge(
          isLabelVisible: !carrito.vacio,
          label: Text('${carrito.unidades}'),
          backgroundColor: colores.primary,
          textColor: colores.onPrimary,
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}
