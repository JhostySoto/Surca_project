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
        ? (conAcciones ? context.textos.bienvenido : '¡Bienvenido a Surca!'.tr)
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
                                      fontFamily: 'NotoSerif',
                                      fontSize: enDosLineas ? 20 : 28,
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
                              conAcciones
                                  ? context.textos.frescoDeLoja
                                  : 'Alimentos frescos directo de Loja, Ecuador'
                                        .tr,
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

/// Botón sin círculo, para la barra verde de computadora.
ButtonStyle _estiloBarraVerde() => IconButton.styleFrom(
  foregroundColor: ColoresMarca.blanco,
  minimumSize: const Size(40, 40),
  fixedSize: const Size(40, 40),
  padding: EdgeInsets.zero,
);

/// Idioma en un círculo, del mismo tamaño que el corazón y el carrito.
class BotonIdiomaRedondo extends StatelessWidget {
  const BotonIdiomaRedondo({super.key, this.enBarra = false});

  final bool enBarra;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final ingles = ControlIdioma.instancia.esIngles;
    return IconButton(
      tooltip: ingles ? 'Cambiar a español' : 'Switch to English',
      style: enBarra ? _estiloBarraVerde() : _estiloRedondo(colores),
      onPressed: ControlIdioma.instancia.alternar,
      // En el teléfono, como en el ingreso: la bandera y las letras. En la
      // barra de computadora, solo la bandera.
      icon: enBarra
          ? BanderaIdioma(ingles: ingles, ancho: 26, redonda: true)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BanderaIdioma(ingles: ingles, ancho: 17),
                const SizedBox(height: 1),
                Text(
                  ingles ? 'EN' : 'ES',
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontSize: 9.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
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
    this.enBarra = false,
  });

  final FiltroCatalogo filtro;
  final VoidCallback alVerFavoritos;
  final bool enBarra;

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
        style: enBarra ? _estiloBarraVerde() : _estiloRedondo(colores),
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
  const BotonModoOscuro({super.key, this.medida, this.enBarra = false});

  /// Sin círculo, para la barra verde de computadora.
  final bool enBarra;

  /// Con tamaño se vuelve un círculo igual al del idioma.
  final Size? medida;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final oscuro = tema.brightness == Brightness.dark;
    return IconButton(
      tooltip: oscuro ? context.textos.modoClaro : context.textos.modoOscuro,
      iconSize: medida == null ? 22 : 19,
      style: enBarra
          ? _estiloBarraVerde()
          : medida == null
          ? _estiloRedondo(tema.colorScheme)
          : IconButton.styleFrom(
              backgroundColor: oscuro
                  ? tema.colorScheme.surfaceContainerLow
                  : Colors.white,
              foregroundColor: tema.colorScheme.secondary,
              side: BorderSide(color: tema.colorScheme.outlineVariant),
              shape: const StadiumBorder(),
              fixedSize: medida,
              minimumSize: medida,
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.standard,
            ),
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
    this.enBarra = false,
  });

  final Carrito carrito;
  final VoidCallback alPulsar;
  final bool enBarra;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: carrito,
      builder: (context, _) => IconButton(
        tooltip: context.textos.miCarrito,
        iconSize: 22,
        style: enBarra ? _estiloBarraVerde() : _estiloRedondo(colores),
        onPressed: alPulsar,
        icon: Badge(
          isLabelVisible: !carrito.vacio,
          label: Text('${carrito.unidades}'),
          backgroundColor: enBarra ? ColoresMarca.terracota : colores.primary,
          textColor: enBarra ? ColoresMarca.blanco : colores.onPrimary,
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}
