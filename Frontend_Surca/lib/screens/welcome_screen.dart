import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/servicio_cuentas.dart';
import '../tema/tema_app.dart';
import '../widgets/adornos_bienvenida.dart';
import '../widgets/boton_grande.dart';
import '../widgets/fondo_campo.dart';
import '../widgets/fondo_gota.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/logo_en_circulo.dart';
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
    duration: const Duration(milliseconds: 3000),
  );

  // El movimiento del fondo. Se pausa cuando esta pantalla no se ve.
  final _vaiven = MovimientoFondo();
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    // Con la app en segundo plano no se gasta nada.
    _ciclo = AppLifecycleListener(
      onHide: _vaiven.pausar,
      onShow: () {
        if (ModalRoute.of(context)?.isCurrent ?? false) _vaiven.seguir();
      },
    );
  }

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

  // Las hojas y los surcos del fondo, y la etiqueta que baja desde arriba.
  late final Animation<double> _fondo = _tramo(0.40, 0.75, Curves.easeOut);
  late final Animation<Offset> _etiqueta = Tween(
    begin: const Offset(0, -1.1),
    end: Offset.zero,
  ).animate(_tramo(0.72, 0.94, Curves.easeOutBack));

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
      _vaiven.pausar();
    } else if (_controller.isDismissed) {
      _controller.forward();
      _vaiven.seguir();
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _controller.dispose();
    _vaiven.dispose();
    super.dispose();
  }

  void _adelantar() {
    if (_controller.value < 0.9) {
      _controller.animateTo(1, duration: const Duration(milliseconds: 700));
    }
  }

  /// Abre el ingreso haciendo crecer la gota desde el centro del botón.
  Future<void> _iniciar(BuildContext boton) async {
    final caja = boton.findRenderObject()! as RenderBox;
    final navegador = Navigator.of(context);
    final origen = caja.localToGlobal(
      caja.size.center(Offset.zero),
      ancestor: navegador.context.findRenderObject(),
    );
    final cuentas = ServicioCuentas.instancia;
    final pendiente = cuentas.listo;
    if (pendiente != null) await pendiente;
    if (!mounted) return;
    _vaiven.pausar();
    // Con la sesión guardada se entra directo, sin escribir otra vez.
    final usuario = cuentas.usuarioActual;
    if (usuario != null) {
      entrarSegunRol(context, usuario.rol);
      return;
    }
    await navegador.pushNamed(LoginScreen.ruta, arguments: origen);
    // Al regresar con la flecha, el fondo vuelve a moverse.
    if (mounted) _vaiven.seguir();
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
        value: (_expansion.value > 0.7
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: ColoresMarca.transparente,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: ColoresMarca.transparente,
              )),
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
              FadeTransition(
                opacity: _fondo,
                child: FondoCampo(vaiven: _vaiven),
              ),
              // En capa propia: el fondo se mueve sin volver a dibujar esto.
              RepaintBoundary(
                child: SafeArea(
                  top: false,
                  child: LayoutBuilder(
                    builder: (context, espacio) {
                      final ancho = espacio.maxWidth - 48;
                      // Se mide el espacio libre, no el tipo de equipo. Si es
                      // más ancho que alto (teléfono acostado o tableta
                      // girada) el logo va a un lado y el texto con el botón
                      // al otro, para aprovechar el ancho.
                      final apaisado = espacio.maxWidth > espacio.maxHeight;
                      final boton = SizeTransition(
                        sizeFactor: _espacioBoton,
                        child: FadeTransition(
                          opacity: _botonOpacidad,
                          child: SlideTransition(
                            position: _botonDesliza,
                            child: Padding(
                              // En vertical se separa del borde para que el
                              // pulgar llegue sin esfuerzo.
                              padding: apaisado
                                  ? const EdgeInsets.only(top: 16)
                                  : EdgeInsets.fromLTRB(
                                      28,
                                      0,
                                      28,
                                      espacio.maxHeight * 0.065,
                                    ),
                              child: Center(
                                heightFactor: 1,
                                child: MarcoDeRamas(
                                  child: Builder(
                                    builder: (boton) => BotonGrande(
                                      texto: 'Iniciar',
                                      claro: true,
                                      pildora: true,
                                      icono: Icons.arrow_forward_rounded,
                                      onPressed: () => _iniciar(boton),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                      final texto = SizeTransition(
                        sizeFactor: _espacioTexto,
                        child: FadeTransition(
                          opacity: _textoOpacidad,
                          child: _nombreYFrase(tema),
                        ),
                      );
                      if (apaisado) {
                        // Izquierda: la etiqueta cuelga y debajo va el logo.
                        // Derecha: el texto y el botón, centrados.
                        final logo = (espacio.maxHeight - 120).clamp(
                          100.0,
                          280.0,
                        );
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  SlideTransition(
                                    position: _etiqueta,
                                    child: const EtiquetaLocal(compacta: true),
                                  ),
                                  Expanded(child: Center(child: _logo(logo))),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(8, 8, 24, 8),
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: SizedBox(
                                      width: espacio.maxWidth / 2 - 32,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [texto, boton],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          SlideTransition(
                            position: _etiqueta,
                            child: const EtiquetaLocal(),
                          ),
                          // Con letra grande o pantalla chica se achica para
                          // que todo entre.
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 8,
                              ),
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: SizedBox(
                                    width: ancho,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _logo(
                                          math.min(
                                            ancho >= 500 ? 300 : 214,
                                            math.min(
                                              ancho,
                                              espacio.maxHeight * 0.30,
                                            ),
                                          ),
                                        ),
                                        texto,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          boton,
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nombreYFrase(TextTheme tema) {
    // Sombra suave para que las letras se lean sobre el paisaje.
    const sombra = [
      Shadow(
        color: ColoresMarca.sombraTitulo,
        blurRadius: 12,
        offset: Offset(0, 2),
      ),
    ];
    final frase = tema.titleLarge?.copyWith(
      color: ColoresMarca.crema,
      shadows: sombra,
    );
    return Column(
      children: [
        const SizedBox(height: 14),
        const FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Brotes(haciaIzquierda: true),
              SizedBox(width: 6),
              Text(
                'Surca',
                style: TextStyle(
                  fontFamily: 'NotoSerif',
                  fontSize: 72,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: ColoresMarca.crema,
                  shadows: sombra,
                ),
              ),
              SizedBox(width: 6),
              Brotes(haciaIzquierda: false),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const SeparadorHojas(),
        const SizedBox(height: 14),
        Text(
          'Del surco a tu mesa.',
          textAlign: TextAlign.center,
          style: frase?.copyWith(fontWeight: FontWeight.w700, fontSize: 24),
        ),
        Text(
          'Productores de Loja, directo contigo.',
          textAlign: TextAlign.center,
          style: frase,
        ),
      ],
    );
  }

  /// El logo se arma dentro de un círculo crema, para que resalte sobre el
  /// verde.
  Widget _logo(double diametro) =>
      LogoEnCirculo(diametro: diametro, armado: _armado, circulo: _circulo);
}
