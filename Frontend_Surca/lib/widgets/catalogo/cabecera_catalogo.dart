import 'package:flutter/material.dart';

import '../../recursos/imagenes.dart';
import '../../l10n/textos.dart';

import '../../data/carrito.dart';
import '../../data/servicio_cuentas.dart';
import '../../models/filtro_catalogo.dart';
import '../../tema/tema_app.dart';
import '../../theme/control_tema.dart';
import '../../l10n/traductor.dart';
import '../bandera_idioma.dart';

/// Saludo con el nombre de la persona y los accesos a favoritos y al carrito.
class CabeceraCatalogo extends StatelessWidget {
  const CabeceraCatalogo({
    super.key,
    required this.filtro,
    required this.carrito,
    required this.alVerFavoritos,
    required this.alVerCarrito,
    this.conAcciones = true,
  });

  final FiltroCatalogo filtro;
  final Carrito carrito;
  final VoidCallback alVerFavoritos;
  final VoidCallback alVerCarrito;

  /// En computadora los botones y el buscador van en la barra de arriba.
  final bool conAcciones;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    // Solo el primer nombre, para que quepa en una línea.
    final nombre = ServicioCuentas.instancia.usuarioActual?.nombre
        .trim()
        .split(' ')
        .first;
    final saludo = nombre == null || nombre.isEmpty
        ? context.textos.bienvenido
        : context.textos.bienvenidoNombre(nombre);
    // En el teléfono, con nombre, el saludo va en dos líneas: junto al logotipo
    // y los botones una sola línea quedaba demasiado pequeña.
    final enDosLineas = conAcciones && nombre != null && nombre.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 16, 22),
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Con un nombre largo o letra grande se achica para quedar en
                    // una línea junto a los botones.
                    Row(
                      children: [
                        // En computadora el logotipo ya está en la barra.
                        if (conAcciones) ...[
                          // Flutter elige la variante de densidad; el tema,
                          // la del modo.
                          Image.asset(
                            Imagenes.marcaPara(Theme.of(context).brightness),
                            width: 40,
                            semanticLabel: context.textos.logoSurca,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Text(
                                    enDosLineas
                                        ? saludo.replaceFirst(', ', ',\n')
                                        : saludo,
                                    maxLines: enDosLineas ? 2 : 1,
                                    style: texto.headlineMedium!.copyWith(
                                      fontSize: enDosLineas ? 20 : 26,
                                      height: enDosLineas ? 1.1 : null,
                                      fontWeight: FontWeight.w700,
                                      color: colores.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: 20,
                          color: colores.secondary,
                        ),
                        const SizedBox(width: 6),
                        // En un teléfono angosto se achica un poco antes
                        // que cortarse.
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              context.textos.frescoDeLoja,
                              maxLines: 1,
                              style: texto.bodyLarge!.copyWith(
                                fontSize: 17,
                                color: colores.secondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (conAcciones) ...[
                const SizedBox(width: 10),
                // El idioma ocupa el lugar que tenía el cambio de tema, que por
                // ahora sale de la cabecera.
                const BotonIdiomaRedondo(),
                const SizedBox(width: 4),
                BotonFavoritos(filtro: filtro, alVerFavoritos: alVerFavoritos),
                const SizedBox(width: 4),
                BotonCarrito(carrito: carrito, alPulsar: alVerCarrito),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Botón redondo y elevado de la cabecera.
ButtonStyle _estiloRedondo(ColorScheme colores) => IconButton.styleFrom(
  backgroundColor: colores.brightness == Brightness.light
      ? ColoresMarca.blanco
      : colores.surfaceContainerLow,
  foregroundColor: colores.secondary,
  // Círculo chico; el área para tocar sigue siendo de 48.
  minimumSize: const Size(40, 40),
  fixedSize: const Size(40, 40),
  padding: EdgeInsets.zero,
  side: BorderSide(color: colores.outlineVariant),
  shape: const CircleBorder(),
  elevation: 3,
  shadowColor: ColoresMarca.sombraSuave,
);

/// Idioma en un círculo, del mismo tamaño que el corazón y el carrito. Muestra
/// el idioma al que se va a pasar.
class BotonIdiomaRedondo extends StatelessWidget {
  const BotonIdiomaRedondo({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final ingles = ControlIdioma.instancia.esIngles;
    return IconButton(
      tooltip: ingles ? 'Cambiar a español' : 'Switch to English',
      style: _estiloRedondo(colores),
      onPressed: ControlIdioma.instancia.alternar,
      icon: BanderaIdioma(ingles: !ingles, ancho: 26, redonda: true),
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
    final colores = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: filtro,
      builder: (context, _) => IconButton(
        tooltip: filtro.soloFavoritos
            ? context.textos.verTodos
            : context.textos.misFavoritos,
        iconSize: 22,
        style: _estiloRedondo(colores),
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

/// Cambia entre modo claro y oscuro: luna para oscurecer, sol para aclarar.
class BotonModoOscuro extends StatelessWidget {
  const BotonModoOscuro({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final oscuro = tema.brightness == Brightness.dark;
    return IconButton(
      tooltip: oscuro ? context.textos.modoClaro : context.textos.modoOscuro,
      iconSize: 22,
      style: _estiloRedondo(tema.colorScheme),
      onPressed: () => ControlTema.instancia.value = oscuro
          ? ThemeMode.light
          : ThemeMode.dark,
      icon: Icon(oscuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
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
        tooltip: context.textos.miCarrito,
        iconSize: 22,
        style: _estiloRedondo(colores),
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
