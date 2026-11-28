import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/boton_grande.dart';
import '../widgets/fondo_gota.dart';
import '../widgets/surca_logo.dart';
import 'login_screen.dart';

/// Bienvenida animada: cae un punto verde al centro, se expande hasta llenar la
/// pantalla, el logo se arma pieza por pieza y aparece el botón para iniciar.
/// Un toque adelanta la animación.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  static const ruta = '/bienvenida';

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4400),
  );

  // La gota.
  late final Animation<double> _caida = _tramo(0.02, 0.15, Curves.easeInQuad);
  late final Animation<double> _rebote = _tramo(0.15, 0.22, Curves.linear);
  late final Animation<double> _expansion = _tramo(
    0.20,
    0.38,
    Curves.easeInOutCubic,
  );

  // El logo sobre su círculo crema.
  late final Animation<double> _circulo = _tramo(
    0.34,
    0.46,
    Curves.easeOutBack,
  );
  late final Animation<double> _armado = _tramo(0.39, 0.78, Curves.linear);

  // El nombre, la frase y el botón.
  late final Animation<double> _espacioTexto = _tramo(
    0.75,
    0.90,
    Curves.easeInOutCubic,
  );
  late final Animation<double> _textoOpacidad = _tramo(
    0.82,
    0.94,
    Curves.easeOut,
  );
  late final Animation<double> _espacioBoton = _tramo(
    0.78,
    0.94,
    Curves.easeInOutCubic,
  );
  late final Animation<double> _botonOpacidad = _tramo(
    0.86,
    1.0,
    Curves.easeOut,
  );
  late final Animation<Offset> _botonDesliza = Tween(
    begin: const Offset(0, 0.4),
    end: Offset.zero,
  ).animate(_tramo(0.85, 1.0, Curves.easeOutCubic));

  Animation<double> _tramo(double inicio, double fin, Curve curva) =>
      CurvedAnimation(
        parent: _controller,
        curve: Interval(inicio, fin, curve: curva),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Si la persona desactivó las animaciones se muestra todo de una vez.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _adelantar() {
    if (_controller.value < 0.9) {
      _controller.animateTo(1, duration: const Duration(milliseconds: 700));
    }
  }

  /// Abre el ingreso haciendo crecer la gota desde el centro del botón.
  void _iniciar(BuildContext boton) {
    final caja = boton.findRenderObject()! as RenderBox;
    final navegador = Navigator.of(context);
    navegador.pushNamed(
      LoginScreen.ruta,
      arguments: caja.localToGlobal(
        caja.size.center(Offset.zero),
        ancestor: navegador.context.findRenderObject(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: _expansion,
      // Con la pantalla ya verde, los íconos del sistema pasan a ser claros.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        // La barra de estado va transparente para que el verde llegue hasta
        // arriba.
        value:
            (_expansion.value > 0.7
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
        child: child!,
      ),
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _adelantar,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FondoGota(caida: _caida, rebote: _rebote, expansion: _expansion),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: LayoutBuilder(
                    builder: (context, espacio) => Column(
                      children: [
                        // Con letra grande o pantalla chica se achica para
                        // que todo entre.
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: espacio.maxWidth,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _logo(
                                      math.min(
                                        290,
                                        math.min(
                                          espacio.maxWidth,
                                          espacio.maxHeight * 0.45,
                                        ),
                                      ),
                                    ),
                                    SizeTransition(
                                      sizeFactor: _espacioTexto,
                                      child: FadeTransition(
                                        opacity: _textoOpacidad,
                                        child: Column(
                                          children: [
                                            const SizedBox(height: 24),
                                            Text(
                                              'Surca',
                                              style: tema.displayLarge
                                                  ?.copyWith(
                                                    color: SurcaColors.crema,
                                                  ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Del surco a tu mesa. Productores de Loja, directo contigo.',
                                              textAlign: TextAlign.center,
                                              style: tema.titleLarge?.copyWith(
                                                color: SurcaColors.crema,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizeTransition(
                          sizeFactor: _espacioBoton,
                          child: FadeTransition(
                            opacity: _botonOpacidad,
                            child: SlideTransition(
                              position: _botonDesliza,
                              child: Builder(
                                builder: (boton) => BotonGrande(
                                  texto: 'Iniciar',
                                  claro: true,
                                  onPressed: () => _iniciar(boton),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// El logo se arma dentro de un círculo crema para que resalte sobre el verde.
  Widget _logo(double diametro) {
    return SizedBox.square(
      dimension: diametro,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ScaleTransition(
            scale: _circulo,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: SurcaColors.crema,
                shape: BoxShape.circle,
              ),
              child: SizedBox.expand(),
            ),
          ),
          // Las piezas solo se ven al entrar en el círculo.
          ClipOval(
            child: SizedBox.expand(
              child: Center(
                child: SurcaLogo(width: diametro * 0.76, armado: _armado),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
