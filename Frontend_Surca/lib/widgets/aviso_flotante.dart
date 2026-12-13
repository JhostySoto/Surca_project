import 'dart:async';

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

/// Qué dice el aviso: cambia el ícono y su color.
enum TipoAviso {
  exito(Icons.check_circle_rounded),
  error(Icons.error_rounded),
  info(Icons.info_rounded);

  const TipoAviso(this.icono);

  final IconData icono;
}

OverlayEntry? _actual;

/// Aviso corto en forma de tarjeta que aparece arriba y se va solo. En el
/// teléfono va centrado bajo la barra de estado; en computadora, arriba a la
/// derecha, debajo de la barra. No atrapa toques: lo que está debajo (el
/// carrito, por ejemplo) se sigue pudiendo tocar.
void mostrarAvisoFlotante(
  BuildContext context,
  String mensaje, {
  TipoAviso tipo = TipoAviso.exito,
  Duration? duracion,
}) => mostrarAvisoEn(
  Overlay.of(context, rootOverlay: true),
  mensaje,
  tipo: tipo,
  duracion: duracion,
);

/// Igual que [mostrarAvisoFlotante], para cuando ya se guardó la capa antes de
/// una espera (la pantalla que lo pidió puede haberse cerrado).
void mostrarAvisoEn(
  OverlayState capa,
  String mensaje, {
  TipoAviso tipo = TipoAviso.exito,
  Duration? duracion,
}) {
  if (!capa.mounted) return;
  _quitar();
  late final OverlayEntry entrada;
  void terminar() {
    if (_actual == entrada) _quitar();
  }

  entrada = OverlayEntry(
    builder: (context) {
      final medidas = MediaQuery.of(context);
      final telefono = medidas.size.width < 600;
      final aviso = IgnorePointer(
        child: _Aviso(
          // Cada aviso es nuevo, para que vuelva a contar su tiempo.
          key: ValueKey(entrada),
          mensaje: mensaje,
          tipo: tipo,
          // Los errores se quedan un poco más, para alcanzar a leerlos.
          duracion:
              duracion ??
              Duration(milliseconds: tipo == TipoAviso.error ? 3500 : 2500),
          alTerminar: terminar,
        ),
      );
      return telefono
          ? Positioned(
              top: medidas.padding.top + 12,
              left: 16,
              right: 16,
              child: Center(child: aviso),
            )
          : Positioned(top: medidas.padding.top + 90, right: 24, child: aviso);
    },
  );
  _actual = entrada;
  capa.insert(entrada);
}

/// Quita el aviso que esté a la vista, si hay uno.
void quitarAviso() => _quitar();

void _quitar() {
  final entrada = _actual;
  _actual = null;
  if (entrada != null && entrada.mounted) entrada.remove();
}

class _Aviso extends StatefulWidget {
  const _Aviso({
    super.key,
    required this.mensaje,
    required this.tipo,
    required this.duracion,
    required this.alTerminar,
  });

  final String mensaje;
  final TipoAviso tipo;
  final Duration duracion;
  final VoidCallback alTerminar;

  @override
  State<_Aviso> createState() => _AvisoState();
}

class _AvisoState extends State<_Aviso> {
  late final Timer _reloj = Timer(widget.duracion, widget.alTerminar);

  @override
  void initState() {
    super.initState();
    _reloj;
  }

  @override
  void dispose() {
    _reloj.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final colorIcono = switch (widget.tipo) {
      TipoAviso.error => colores.error,
      TipoAviso.info => colores.secondary,
      TipoAviso.exito => colores.primary,
    };
    // Entra bajando un poco mientras aparece.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (context, t, hijo) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, -12 * (1 - t)),
          child: hijo,
        ),
      ),
      child: Semantics(
        liveRegion: true,
        child: Material(
          color: colores.brightness == Brightness.light
              ? ColoresMarca.blanco
              : colores.surfaceContainerHigh,
          elevation: 8,
          shadowColor: ColoresMarca.sombra,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: widget.tipo == TipoAviso.error
                  ? colores.error.withValues(alpha: 0.5)
                  : colores.outlineVariant,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 20, 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.tipo.icono, color: colorIcono),
                const SizedBox(width: 10),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(
                      widget.mensaje,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: colores.onSurface,
                      ),
                    ),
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
