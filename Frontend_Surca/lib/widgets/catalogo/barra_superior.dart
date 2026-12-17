import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../recursos/imagenes.dart';
import '../../data/carrito.dart';
import '../../data/servicio_cuentas.dart';
import '../../models/filtro_catalogo.dart';
import '../../tema/tema_app.dart';
import '../barra_liquida.dart';
import 'cabecera_catalogo.dart';
import 'campo_busqueda.dart';
import 'desplegable.dart';

/// Barra de arriba para ventanas de computadora: marca, buscador, secciones al
/// centro y, a la derecha, modo oscuro, favoritos, carrito y la cuenta.
class BarraSuperior extends StatelessWidget {
  const BarraSuperior({
    super.key,
    required this.secciones,
    required this.actual,
    required this.alElegir,
    required this.filtro,
    this.carrito,
    required this.alBuscar,
    this.alVerFavoritos,
    this.alVerCarrito,
    this.sugerencia,
    this.alEnviarBusqueda,
    this.menuCuenta,
  });

  /// Panel que se despliega desde el botón de la cuenta. Sin él, el botón
  /// elige la última sección.
  final Widget Function(VoidCallback cerrar)? menuCuenta;

  /// Las secciones de siempre. La última (perfil) va como botón a la derecha.
  final List<Seccion> secciones;
  final int actual;
  final ValueChanged<int> alElegir;
  final FiltroCatalogo filtro;

  /// Sin carrito (el productor) tampoco salen favoritos.
  final Carrito? carrito;

  /// Texto de ayuda del buscador.
  final String? sugerencia;

  /// Al tocar el buscador desde otra sección hay que volver al catálogo.
  final VoidCallback alBuscar;
  final VoidCallback? alVerFavoritos;
  final VoidCallback? alVerCarrito;

  /// Al presionar Enter en el buscador.
  final VoidCallback? alEnviarBusqueda;

  @override
  Widget build(BuildContext context) {
    final perfil = secciones.length - 1;
    return Material(
      key: const Key('barra_superior'),
      color: ColoresMarca.transparente,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [ColoresMarca.campoTinta, ColoresMarca.campoLuz],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: LayoutBuilder(
            builder: (context, espacio) {
              final amplio = espacio.maxWidth >= 1200;
              return Row(
                children: [
                  const _Marca(),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: amplio ? 300 : 210,
                    child: Listener(
                      onPointerDown: (_) => alBuscar(),
                      child: CampoBusqueda(
                        controlador: filtro.busqueda,
                        sugerencia: sugerencia,
                        margen: EdgeInsets.zero,
                        alEnviar: alEnviarBusqueda,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    // Si el espacio no alcanza, las secciones se achican.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          for (var i = 0; i < perfil; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            _Seccion(
                              seccion: secciones[i],
                              elegida: i == actual,
                              alPulsar: () => alElegir(i),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const BotonIdiomaRedondo(),
                  if (carrito case final carrito?) ...[
                    const SizedBox(width: 4),
                    BotonFavoritos(
                      filtro: filtro,
                      alVerFavoritos: alVerFavoritos!,
                    ),
                    const SizedBox(width: 4),
                    BotonCarrito(carrito: carrito, alPulsar: alVerCarrito!),
                  ],
                  const SizedBox(width: 12),
                  _Cuenta(
                    seccion: secciones[perfil],
                    elegida: actual == perfil,
                    conNombre: amplio,
                    alPulsar: () => alElegir(perfil),
                    menu: menuCuenta,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Va sobre un círculo crema propio: usa siempre la versión clara.
        CircleAvatar(
          radius: 23,
          backgroundColor: ColoresMarca.crema,
          child: Image.asset(
            Imagenes.marca,
            width: 40,
            semanticLabel: context.textos.logoSurca,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Surca',
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.w700,
            color: ColoresMarca.blanco,
          ),
        ),
      ],
    );
  }
}

/// Ícono en un círculo con su nombre. La elegida queda sobre una píldora.
class _Seccion extends StatelessWidget {
  const _Seccion({
    required this.seccion,
    required this.elegida,
    required this.alPulsar,
  });

  final Seccion seccion;
  final bool elegida;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida ? ColoresMarca.neblinaClara : ColoresMarca.transparente,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: alPulsar,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 18, 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: elegida
                      ? ColoresMarca.blanco
                      : ColoresMarca.neblinaClara,
                  child: Icon(
                    seccion.icono,
                    size: 20,
                    color: elegida
                        ? ColoresMarca.verdeOscuro
                        : ColoresMarca.blanco,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  seccion.texto,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: 16,
                    fontWeight: elegida ? FontWeight.w700 : FontWeight.w600,
                    color: ColoresMarca.blanco,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón de la cuenta, donde otras páginas ponen "Iniciar sesión": aquí la
/// persona ya entró, así que muestra su nombre y lleva al perfil.
class _Cuenta extends StatelessWidget {
  const _Cuenta({
    required this.seccion,
    required this.elegida,
    required this.conNombre,
    required this.alPulsar,
    this.menu,
  });

  final Seccion seccion;
  final bool elegida;
  final bool conNombre;
  final VoidCallback alPulsar;
  final Widget Function(VoidCallback cerrar)? menu;

  @override
  Widget build(BuildContext context) {
    final panel = menu;
    if (panel == null) return _boton(context, alPulsar, null);
    return Desplegable(
      panel: panel,
      boton: (context, avance, alternar) => _boton(context, alternar, avance),
    );
  }

  Widget _boton(
    BuildContext context,
    VoidCallback alPulsar,
    Animation<double>? avance,
  ) {
    final nombre = ServicioCuentas.instancia.usuarioActual?.nombre
        .trim()
        .split(' ')
        .first;
    final estilo = FilledButton.styleFrom(
      backgroundColor: elegida ? ColoresMarca.verdeSuave : ColoresMarca.crema,
      foregroundColor: ColoresMarca.tinta,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      shape: const StadiumBorder(),
    );
    if (!conNombre) {
      return IconButton(
        tooltip: seccion.texto,
        style: estilo,
        onPressed: alPulsar,
        icon: Icon(seccion.icono),
      );
    }
    final texto = Text(
      nombre == null || nombre.isEmpty ? seccion.texto : nombre,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 220),
      child: Tooltip(
        message: seccion.texto,
        child: FilledButton.icon(
          style: estilo,
          onPressed: alPulsar,
          icon: Icon(seccion.icono),
          // La flechita avisa que se despliega y gira al abrir.
          label: avance == null
              ? texto
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: texto),
                    RotationTransition(
                      turns: Tween(begin: 0.0, end: 0.5).animate(avance),
                      child: const Icon(Icons.expand_more_rounded),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
