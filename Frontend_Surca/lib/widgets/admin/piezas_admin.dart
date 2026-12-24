import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../l10n/traductor.dart';

// Piezas que comparten las secciones del panel del administrador.

/// Título con la letra de la marca.
TextStyle letraTitulo(BuildContext context, double tamano) => TextStyle(
  fontFamily: 'NotoSerif',
  fontWeight: FontWeight.w700,
  fontSize: tamano,
  color: Theme.of(context).colorScheme.primary,
);

/// Letra pequeña y tenue.
TextStyle letraTenue(BuildContext context, [double tamano = 12]) => TextStyle(
  fontSize: tamano,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

class TarjetaAdmin extends StatelessWidget {
  const TarjetaAdmin({
    super.key,
    required this.child,
    this.relleno = const EdgeInsets.all(16),
    this.franja,
  });

  /// Barra de color en el borde izquierdo, para reconocer el tipo de un vistazo.
  final Color? franja;

  final Widget child;
  final EdgeInsets relleno;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tarjeta = Container(
      padding: franja == null
          ? relleno
          : relleno.copyWith(left: relleno.left + 4),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.outlineVariant),
      ),
      child: child,
    );
    if (franja == null) return tarjeta;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          tarjeta,
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: franja!),
          ),
        ],
      ),
    );
  }
}

/// Una fila de tarjetas del mismo ancho y alto. Los lugares que faltan para
/// llegar a [columnas] quedan vacíos.
class FilaPareja extends StatelessWidget {
  const FilaPareja({super.key, required this.columnas, required this.hijos});

  final int columnas;
  final List<Widget> hijos;

  /// Reparte [hijos] en las filas que hagan falta.
  static List<Widget> repartir(int columnas, List<Widget> hijos) => [
    for (var i = 0; i < hijos.length; i += columnas)
      FilaPareja(
        columnas: columnas,
        hijos: hijos.skip(i).take(columnas).toList(),
      ),
  ];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: columnas == 1
        ? SizedBox(width: double.infinity, child: hijos.first)
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < columnas; i++) ...[
                  if (i > 0) const SizedBox(width: 14),
                  Expanded(
                    child: i < hijos.length ? hijos[i] : const SizedBox(),
                  ),
                ],
              ],
            ),
          ),
  );
}

/// Etiqueta redondeada: un estado, un rol o un contador.
class Pastilla extends StatelessWidget {
  const Pastilla(
    this.texto, {
    super.key,
    required this.fondo,
    required this.letra,
    this.conBorde = false,
  });

  /// Sin color, solo con borde.
  factory Pastilla.neutra(BuildContext context, String texto) => Pastilla(
    texto,
    fondo: Colors.transparent,
    letra: Theme.of(context).colorScheme.onSurfaceVariant,
    conBorde: true,
  );

  final String texto;
  final Color fondo;
  final Color letra;
  final bool conBorde;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
    decoration: BoxDecoration(
      color: fondo,
      borderRadius: BorderRadius.circular(20),
      border: conBorde
          ? Border.all(color: Theme.of(context).colorScheme.outlineVariant)
          : null,
    ),
    child: Text(
      texto,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: letra),
    ),
  );
}

/// Aviso de que lo que se ve es inventado. Va siempre a la vista.
class AvisoSimulado extends StatelessWidget {
  const AvisoSimulado({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.info_outline_rounded, size: 14, color: colores.secondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            'Datos simulados de ejemplo'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colores.secondary,
            ),
          ),
        ),
      ],
    );
  }
}

class BuscadorAdmin extends StatelessWidget {
  const BuscadorAdmin({
    super.key,
    required this.controlador,
    required this.pista,
  });

  final TextEditingController controlador;
  final String pista;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    OutlineInputBorder borde(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color),
    );
    return SizedBox(
      height: 42,
      child: TextField(
        key: const Key('buscar_admin'),
        controller: controlador,
        style: const TextStyle(fontSize: 14),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: pista,
          hintStyle: letraTenue(context, 13),
          hintMaxLines: 1,
          filled: true,
          fillColor: colores.surfaceContainerLow,
          contentPadding: EdgeInsets.zero,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: controlador.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Borrar búsqueda'.tr,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: controlador.clear,
                ),
          enabledBorder: borde(colores.outlineVariant),
          focusedBorder: borde(colores.primary),
        ),
      ),
    );
  }
}

/// Lista desplegable con la opción elegida a la vista.
class Desplegable<T> extends StatelessWidget {
  const Desplegable({
    super.key,
    required this.valor,
    required this.opciones,
    required this.alElegir,
    this.icono,
  });

  final T valor;
  final List<(T, String)> opciones;
  final ValueChanged<T> alElegir;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final letra = TextStyle(
      fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: colores.onSurface,
    );
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colores.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 17, color: colores.onSurfaceVariant),
            const SizedBox(width: 6),
          ],
          DropdownButtonHideUnderline(
            // Null también es una opción válida ("Todo"), por eso el índice.
            child: DropdownButton<int>(
              value: opciones.indexWhere((o) => o.$1 == valor),
              isDense: true,
              borderRadius: BorderRadius.circular(10),
              dropdownColor: colores.surfaceContainerLow,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
              style: letra,
              items: [
                for (final (i, o) in opciones.indexed)
                  DropdownMenuItem(value: i, child: Text(o.$2)),
              ],
              onChanged: (i) => alElegir(opciones[i!].$1),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ícono y color de una opción de [Filtros] que se muestra como recuadro.
typedef EstiloFiltro = ({IconData icono, Color color});

/// Botones para ver solo una parte de la lista, cada uno con su conteo.
class Filtros extends StatelessWidget {
  const Filtros({
    super.key,
    required this.opciones,
    required this.actual,
    required this.alElegir,
    this.estilos = const [],
  });

  /// Con un estilo por opción se ven como recuadros de color.
  final List<EstiloFiltro> estilos;

  final List<(String, int)> opciones;
  final int actual;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    if (estilos.length == opciones.length) return _recuadros(context);
    return _enFila(context, [
      for (final (i, (nombre, cuantos)) in opciones.indexed)
        Semantics(
          selected: i == actual,
          button: true,
          child: Material(
            color: i == actual ? colores.primary : colores.surfaceContainerLow,
            shape: StadiumBorder(
              side: BorderSide(
                color: i == actual ? colores.primary : colores.outlineVariant,
              ),
            ),
            child: InkWell(
              key: Key('filtro_admin_$i'),
              customBorder: const StadiumBorder(),
              onTap: () => alElegir(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                child: Text(
                  '$nombre ($cuantos)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: i == actual ? colores.onPrimary : colores.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
    ]);
  }

  Widget _recuadros(BuildContext context) => _enFila(context, [
    for (var i = 0; i < opciones.length; i++) _recuadro(context, i),
  ]);

  /// Una sola fila que se desliza de lado, con el dedo o con el ratón.
  Widget _enFila(BuildContext context, List<Widget> hijos) =>
      ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
          scrollbars: false,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (i, hijo) in hijos.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                hijo,
              ],
            ],
          ),
        ),
      );

  Widget _recuadro(BuildContext context, int i) {
    final colores = Theme.of(context).colorScheme;
    final (nombre, cuantos) = opciones[i];
    final (:icono, :color) = estilos[i];
    final elegido = i == actual;
    final letra = elegido ? colores.surface : colores.onSurface;
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: color.withValues(alpha: elegido ? 1 : 0.35)),
    );
    return Semantics(
      selected: elegido,
      button: true,
      child: Material(
        color: elegido
            ? color
            : Color.alphaBlend(
                color.withValues(alpha: 0.09),
                colores.surfaceContainerLow,
              ),
        shape: forma,
        child: InkWell(
          key: Key('filtro_admin_$i'),
          customBorder: forma,
          onTap: () => alElegir(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icono, size: 16, color: elegido ? letra : color),
                const SizedBox(width: 6),
                Text(
                  nombre,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: letra,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$cuantos',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: elegido ? letra : color,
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

/// Botón con borde y ícono al final, como en las tarjetas.
class BotonBorde extends StatelessWidget {
  const BotonBorde({
    super.key,
    required this.texto,
    required this.icono,
    required this.alPulsar,
    this.color,
    this.compacto = false,
  });

  final bool compacto;

  final String texto;
  final IconData icono;
  final VoidCallback? alPulsar;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tinta = color ?? Theme.of(context).colorScheme.primary;
    return OutlinedButton.icon(
      onPressed: alPulsar,
      iconAlignment: IconAlignment.end,
      style: OutlinedButton.styleFrom(
        foregroundColor: tinta,
        side: BorderSide(color: tinta.withValues(alpha: 0.55)),
        minimumSize: Size(0, compacto ? 32 : 42),
        // El mismo alto en la computadora y en el teléfono.
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.symmetric(horizontal: compacto ? 10 : 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icono, size: 17),
      label: Text(
        texto,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }
}
