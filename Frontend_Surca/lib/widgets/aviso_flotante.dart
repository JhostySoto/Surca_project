import 'dart:async';

import 'package:flutter/material.dart';

import '../tema/tema_app.dart';

OverlayEntry? _actual;

/// Aviso corto que aparece arriba a la derecha, debajo de la barra, y se va
/// solo. Se usa en computadora; en el teléfono el aviso sigue saliendo abajo.
void mostrarAvisoFlotante(BuildContext context, String mensaje) {
  final capa = Overlay.of(context, rootOverlay: true);
  _quitar();
  late final OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (context) => Positioned(
      top: MediaQuery.paddingOf(context).top + 90,
      right: 24,
      child: _Aviso(
        // Cada aviso es nuevo, para que vuelva a contar su tiempo.
        key: ValueKey(entrada),
        mensaje: mensaje,
        alTerminar: () {
          if (_actual == entrada) _quitar();
        },
      ),
    ),
  );
  _actual = entrada;
  capa.insert(entrada);
}

void _quitar() {
  final entrada = _actual;
  _actual = null;
  if (entrada != null && entrada.mounted) entrada.remove();
}

class _Aviso extends StatefulWidget {
  const _Aviso({super.key, required this.mensaje, required this.alTerminar});

  final String mensaje;
  final VoidCallback alTerminar;

  @override
  State<_Aviso> createState() => _AvisoState();
}

class _AvisoState extends State<_Aviso> {
  late final Timer _reloj = Timer(
    const Duration(seconds: 2),
    widget.alTerminar,
  );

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
            side: BorderSide(color: colores.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 20, 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: colores.primary),
                const SizedBox(width: 10),
                ConstrainedBox(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
