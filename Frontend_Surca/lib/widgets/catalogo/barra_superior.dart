import 'package:flutter/foundation.dart';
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
        decoration: const BoxDecoration(color: ColoresMarca.campoTinta),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                      child: _Secciones(
                        secciones: secciones.sublist(0, perfil),
                        actual: actual,
                        alElegir: alElegir,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const BotonModoOscuro(enBarra: true),
                  const SizedBox(width: 4),
                  const BotonIdiomaRedondo(enBarra: true),
                  if (carrito case final carrito?) ...[
                    const SizedBox(width: 4),
                    BotonFavoritos(
                      filtro: filtro,
                      alVerFavoritos: alVerFavoritos!,
                      enBarra: true,
                    ),
                    const SizedBox(width: 4),
                    BotonCarrito(
                      carrito: carrito,
                      alPulsar: alVerCarrito!,
                      enBarra: true,
                    ),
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

/// Las secciones, con un solo resaltado que se desliza de una a otra: el
/// borde que va adelante llega primero y el de atrás lo alcanza.
class _Secciones extends StatefulWidget {
  const _Secciones({
    required this.secciones,
    required this.actual,
    required this.alElegir,
  });

  final List<Seccion> secciones;

  /// Puede no ser ninguna de estas (el perfil): ahí el resaltado se apaga.
  final int actual;
  final ValueChanged<int> alElegir;

  @override
  State<_Secciones> createState() => _SeccionesState();
}

class _SeccionesState extends State<_Secciones>
    with SingleTickerProviderStateMixin {
  late final _avance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );
  final _fila = GlobalKey();
  late final _claves = [for (final _ in widget.secciones) GlobalKey()];

  /// Dónde quedó cada sección dentro de la fila.
  List<Rect> _lugares = const [];

  /// Desde dónde sale el resaltado y la última sección donde estuvo.
  Rect? _desde;
  late int _ultima = widget.actual < widget.secciones.length
      ? widget.actual
      : 0;

  bool get _visible => widget.actual < widget.secciones.length;

  @override
  void didUpdateWidget(_Secciones anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.actual == widget.actual || !_visible) return;
    // Desde donde se ve ahora, aunque venga a medio camino.
    final venia = anterior.actual < widget.secciones.length;
    _desde = venia ? _resaltado() : null;
    _ultima = widget.actual;
    if (_desde == null || MediaQuery.disableAnimationsOf(context)) {
      _avance.value = 1;
    } else {
      _avance.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _avance.dispose();
    super.dispose();
  }

  Rect? _resaltado() {
    if (_ultima >= _lugares.length) return null;
    final destino = _lugares[_ultima];
    final desde = _desde;
    if (desde == null || _avance.value == 1) return destino;
    final rapido = Curves.easeOutCubic.transform(_avance.value);
    final lento = Curves.easeInOutCubic.transform(_avance.value);
    final derecha = destino.left > desde.left;
    return Rect.fromLTRB(
      desde.left + (destino.left - desde.left) * (derecha ? lento : rapido),
      destino.top,
      desde.right + (destino.right - desde.right) * (derecha ? rapido : lento),
      destino.bottom,
    );
  }

  /// Los anchos cambian con el idioma y con la letra en negrita.
  void _medir() {
    if (!mounted) return;
    final fila = _fila.currentContext?.findRenderObject() as RenderBox?;
    if (fila == null) return;
    final nuevos = <Rect>[];
    for (final clave in _claves) {
      final caja = clave.currentContext?.findRenderObject() as RenderBox?;
      if (caja == null) return;
      nuevos.add(caja.localToGlobal(Offset.zero, ancestor: fila) & caja.size);
    }
    if (!listEquals(nuevos, _lugares)) setState(() => _lugares = nuevos);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _medir());
    return Stack(
      key: _fila,
      children: [
        AnimatedBuilder(
          animation: _avance,
          builder: (context, _) {
            final lugar = _resaltado();
            if (lugar == null) return const SizedBox.shrink();
            return Positioned.fromRect(
              rect: lugar,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _visible ? 1 : 0,
                child: const _Resaltado(),
              ),
            );
          },
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.secciones.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              _Seccion(
                key: _claves[i],
                seccion: widget.secciones[i],
                elegida: i == widget.actual,
                alPulsar: () => widget.alElegir(i),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Fondo claro con una línea dorada fina abajo.
class _Resaltado extends StatelessWidget {
  const _Resaltado();

  @override
  Widget build(BuildContext context) => const ClipRRect(
    borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: ColoresMarca.neblinaClara,
        border: Border(
          bottom: BorderSide(width: 1.5, color: ColoresMarca.dorado),
        ),
      ),
    ),
  );
}

/// Ícono y nombre de una sección.
class _Seccion extends StatelessWidget {
  const _Seccion({
    super.key,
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
        type: MaterialType.transparency,
        child: InkWell(
          onTap: alPulsar,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
            child: Row(
              children: [
                Icon(seccion.icono, size: 20, color: ColoresMarca.blanco),
                const SizedBox(width: 9),
                Text(
                  seccion.texto,
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: 16,
                    fontWeight: elegida ? FontWeight.w700 : FontWeight.w500,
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
      backgroundColor: elegida
          ? ColoresMarca.amarilloFuerte
          : ColoresMarca.amarillo,
      foregroundColor: ColoresMarca.tinta,
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      textStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
