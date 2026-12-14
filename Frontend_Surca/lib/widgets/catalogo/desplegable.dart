import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Panel que se despliega suave debajo de su botón y se recoge igual. Se cierra
/// al tocar fuera o con Escape.
class Desplegable extends StatefulWidget {
  const Desplegable({super.key, required this.boton, required this.panel});

  /// El botón que lo abre. [avance] va de 0 (cerrado) a 1 (abierto).
  final Widget Function(
    BuildContext context,
    Animation<double> avance,
    VoidCallback alternar,
  )
  boton;

  /// El contenido, con la manera de cerrarlo.
  final Widget Function(VoidCallback cerrar) panel;

  @override
  State<Desplegable> createState() => _DesplegableState();
}

class _DesplegableState extends State<Desplegable>
    with SingleTickerProviderStateMixin {
  final _control = MenuController();

  late final _animacion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 220),
  );

  late final _curva = CurvedAnimation(
    parent: _animacion,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void dispose() {
    _curva.dispose();
    _animacion.dispose();
    super.dispose();
  }

  void _alternar() {
    // Mientras se está recogiendo, tocar el botón lo vuelve a abrir.
    final abierto =
        _control.isOpen && _animacion.status != AnimationStatus.reverse;
    abierto ? _control.close() : _control.open();
  }

  @override
  Widget build(BuildContext context) {
    // Sin animaciones si la persona las desactivó.
    final quieto = MediaQuery.disableAnimationsOf(context);
    return RawMenuAnchor(
      controller: _control,
      onOpenRequested: (_, mostrar) {
        mostrar();
        quieto ? _animacion.value = 1 : _animacion.forward();
      },
      onCloseRequested: (ocultar) {
        if (quieto) {
          _animacion.value = 0;
          ocultar();
        } else {
          _animacion.reverse().whenComplete(ocultar);
        }
      },
      overlayBuilder: (context, datos) {
        final arriba = datos.anchorRect.bottom + 8;
        return Positioned(
          top: arriba,
          right: datos.overlaySize.width - datos.anchorRect.right,
          child: TapRegion(
            groupId: datos.tapRegionGroupId,
            onTapOutside: (_) => _control.close(),
            child: CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.escape):
                    _control.close,
              },
              child: FocusScope(
                autofocus: true,
                child: _hoja(context, datos.overlaySize.height - arriba - 8),
              ),
            ),
          ),
        );
      },
      builder: (context, _, _) => widget.boton(context, _curva, _alternar),
    );
  }

  Widget _hoja(BuildContext context, double altoMaximo) {
    final colores = Theme.of(context).colorScheme;
    return FadeTransition(
      opacity: _curva,
      child: ScaleTransition(
        // Crece desde la esquina donde está el botón.
        alignment: Alignment.topRight,
        scale: Tween(begin: 0.94, end: 1.0).animate(_curva),
        child: Material(
          color: colores.surfaceContainer,
          elevation: 8,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: AnimatedBuilder(
            animation: _curva,
            // El alto crece de arriba hacia abajo.
            builder: (context, contenido) => Align(
              alignment: Alignment.topCenter,
              widthFactor: 1,
              heightFactor: _curva.value,
              child: contenido,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: altoMaximo),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: widget.panel(_control.close),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
