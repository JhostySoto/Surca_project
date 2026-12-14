import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Suaviza el cambio entre claro y oscuro: deja encima una foto de como se veía
/// la pantalla y la desvanece, así todo cambia a la vez.
class FundidoTema extends StatefulWidget {
  const FundidoTema({super.key, required this.child});

  final Widget child;

  @override
  State<FundidoTema> createState() => FundidoTemaState();
}

class FundidoTemaState extends State<FundidoTema>
    with SingleTickerProviderStateMixin {
  final _pantalla = GlobalKey();

  late final _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..addStatusListener(_alTerminar);

  late final _opacidad = Tween(
    begin: 1.0,
    end: 0.0,
  ).chain(CurveTween(curve: Curves.easeInOut)).animate(_animacion);

  ui.Image? _foto;

  /// Se llama justo antes de cambiar los colores.
  void capturar() {
    // Sin animaciones si la persona las desactivó.
    if (MediaQuery.disableAnimationsOf(context)) return;
    final borde =
        _pantalla.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (borde == null) return;
    final ui.Image foto;
    try {
      foto = borde.toImageSync(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
    } catch (_) {
      // Sin foto, el cambio simplemente es de una vez.
      return;
    }
    final anterior = _foto;
    setState(() => _foto = foto);
    anterior?.dispose();
    _animacion.forward(from: 0);
  }

  void _alTerminar(AnimationStatus estado) {
    if (estado != AnimationStatus.completed) return;
    final foto = _foto;
    setState(() => _foto = null);
    foto?.dispose();
  }

  @override
  void dispose() {
    _animacion.dispose();
    _foto?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(key: _pantalla, child: widget.child),
        if (_foto != null)
          // La foto no estorba: se puede seguir tocando mientras se desvanece.
          IgnorePointer(
            child: FadeTransition(
              opacity: _opacidad,
              child: RawImage(image: _foto, fit: BoxFit.fill),
            ),
          ),
      ],
    );
  }
}
