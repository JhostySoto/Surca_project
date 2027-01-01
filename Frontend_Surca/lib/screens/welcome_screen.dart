import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/servicio_cuentas.dart';
import '../tema/tema_app.dart';
import '../widgets/adornos_bienvenida.dart';
import '../widgets/amplio/columna_entrar.dart';
import '../widgets/boton_grande.dart';
import '../widgets/catalogo/cabecera_catalogo.dart';
import '../widgets/fondo_campo.dart';
import '../widgets/fondo_gota.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/logo_en_circulo.dart';
import '../theme/app_theme.dart';
import 'catalogo_screen.dart';
import 'login_screen.dart';
import 'registro_repartidor_screen.dart';
import '../widgets/boton_idioma.dart';
import '../l10n/textos.dart';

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
    duration: const Duration(milliseconds: 1300),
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
      _controller.animateTo(1, duration: const Duration(milliseconds: 400));
    }
  }

  /// Abre el catálogo en la vista pública.
  Future<void> _explorar() async {
    _vaiven.pausar();
    await Navigator.of(context).pushNamed(CatalogoScreen.rutaPublica);
    if (mounted) _vaiven.seguir();
  }

  /// El repartidor tiene su propio registro, con otros datos.
  Future<void> _repartidor() async {
    _vaiven.pausar();
    await Navigator.of(context).pushNamed(RegistroRepartidorScreen.ruta);
    if (mounted) _vaiven.seguir();
  }

  /// Abre el ingreso, o entra directo si la sesión está guardada.
  Future<void> _iniciar() async {
    final navegador = Navigator.of(context);
    final cuentas = ServicioCuentas.instancia;
    final pendiente = cuentas.listo;
    if (pendiente != null) await pendiente;
    if (!mounted) return;
    _vaiven.pausar();
    // Con la sesión guardada se entra directo, sin escribir otra vez.
    final usuario = cuentas.usuarioActual;
    if (usuario != null) {
      entrarSegunRol(context, usuario.rol, saludar: false);
      return;
    }
    await navegador.pushNamed(LoginScreen.ruta);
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
          child: LayoutBuilder(
            builder: (context, ventana) {
              // En computadora: a la izquierda el logo sobre el campo y a la
              // derecha las formas de entrar.
              final columnas =
                  ventana.maxWidth >= 1000 && ventana.maxHeight >= 600;
              final panel = columnas
                  ? (ventana.maxWidth * 0.38).clamp(420.0, 600.0)
                  : 0.0;
              return Stack(
                fit: StackFit.expand,
                children: [
                  // La gota cae al centro de toda la página.
                  Positioned.fill(
                    child: FondoGota(
                      caida: _caida,
                      rebote: _rebote,
                      expansion: _expansion,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    right: panel,
                    child: FadeTransition(
                      opacity: _fondo,
                      child: FondoCampo(vaiven: _vaiven),
                    ),
                  ),
                  // En modo oscuro el paisaje se apaga un poco.
                  if (Theme.of(context).brightness == Brightness.dark)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      right: panel,
                      child: FadeTransition(
                        opacity: _fondo,
                        child: const IgnorePointer(
                          child: ColoredBox(color: Color(0x80000000)),
                        ),
                      ),
                    ),
                  if (columnas) ...[
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      right: panel,
                      child: RepaintBoundary(child: _columnaMarca(tema)),
                    ),
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      width: panel,
                      child: ColumnaEntrar(
                        entrada: _fondo,
                        alIniciar: _iniciar,
                        alExplorar: _explorar,
                        alRepartidor: _repartidor,
                      ),
                    ),
                  ] else
                    // En capa propia: el fondo se mueve sin volver a dibujar esto.
                    RepaintBoundary(
                      child: SafeArea(
                        top: false,
                        child: LayoutBuilder(
                          builder: (context, espacio) {
                            final ancho = espacio.maxWidth - 48;
                            // Se mide el espacio libre, no el tipo de equipo. Solo
                            // si falta alto (teléfono acostado) el logo va a un lado
                            // y el texto con el botón al otro. En computadora y
                            // tableta todo va al centro.
                            final apaisado =
                                espacio.maxWidth > espacio.maxHeight &&
                                espacio.maxHeight < 500;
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
                                            // Más arriba, lejos del borde.
                                            espacio.maxHeight * 0.09,
                                          ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Center(
                                          heightFactor: 1,
                                          // Ramas solo arriba: así los tres
                                          // botones quedan a la misma distancia.
                                          child: MarcoDeRamas(
                                            abajo: false,
                                            child: BotonGrande(
                                              texto: context
                                                  .textos
                                                  .accesoIniciarSesion,
                                              claro: true,
                                              pildora: true,
                                              icono:
                                                  Icons.arrow_forward_rounded,
                                              onPressed: _iniciar,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: apaisado ? 8 : 16),
                                        _botonExplorar(),
                                        SizedBox(height: apaisado ? 8 : 16),
                                        _enlaceRepartidor(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                            final texto = SizeTransition(
                              sizeFactor: _espacioTexto,
                              child: FadeTransition(
                                opacity: _textoOpacidad,
                                // A todo el ancho: sin esto queda pegado a la
                                // izquierda en ventanas grandes.
                                child: SizedBox(
                                  width: double.infinity,
                                  child: _nombreYFrase(tema),
                                ),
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
                                          child: const EtiquetaLocal(
                                            compacta: true,
                                          ),
                                        ),
                                        Expanded(
                                          child: Center(child: _logo(logo)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        8,
                                        8,
                                        24,
                                        8,
                                      ),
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
                                                  ancho >= 500 ? 300 : 178,
                                                  math.min(
                                                    ancho,
                                                    espacio.maxHeight * 0.25,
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
                  // En el teléfono va a la izquierda: a la derecha no cabe sin
                  // pisar la etiqueta del centro.
                  if (!columnas)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: SafeArea(
                        // Mientras no se ve, tampoco se puede tocar.
                        child: AnimatedBuilder(
                          animation: _fondo,
                          builder: (context, child) => IgnorePointer(
                            ignoring: _fondo.value < 0.5,
                            child: child,
                          ),
                          child: FadeTransition(
                            opacity: _fondo,
                            child: const Padding(
                              padding: EdgeInsets.only(left: 28, top: 18),
                              child: BotonModoOscuro(
                                medida: medidaBotonCabecera,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  // Aparece junto con el resto de la bienvenida.
                  Positioned(
                    top: 0,
                    right: 0,
                    child: SafeArea(
                      child: FadeTransition(
                        opacity: _fondo,
                        child: Padding(
                          // En el teléfono, separado de la esquina igual que
                          // el del tema.
                          padding: columnas
                              ? const EdgeInsets.all(8)
                              : const EdgeInsets.only(right: 18, top: 18),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (columnas) ...const [
                                BotonModoOscuro(medida: medidaBotonCabecera),
                                SizedBox(width: 8),
                              ],
                              const BotonIdioma(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Izquierda: la etiqueta cuelga arriba y debajo van el logo y el nombre.
  Widget _columnaMarca(TextTheme tema) {
    return LayoutBuilder(
      builder: (context, espacio) => Column(
        children: [
          SlideTransition(position: _etiqueta, child: const EtiquetaLocal()),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                // Con la ventana baja se achica para que todo entre.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: math.min(560, espacio.maxWidth - 48),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _logo(math.min(240, espacio.maxHeight * 0.29)),
                        SizeTransition(
                          sizeFactor: _espacioTexto,
                          child: FadeTransition(
                            opacity: _textoOpacidad,
                            child: SizedBox(
                              width: double.infinity,
                              child: _nombreYFrase(tema),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Primero mirar: no pide cuenta. Va en marrón tierra para no confundirlo
  /// con "Iniciar sesión".
  Widget _botonExplorar() {
    return OutlinedButton.icon(
      onPressed: _explorar,
      style: OutlinedButton.styleFrom(
        backgroundColor: ColoresMarca.marron,
        foregroundColor: SurcaFijos.crema,
        elevation: 3,
        side: BorderSide(color: SurcaFijos.crema.withValues(alpha: 0.45)),
        shape: const StadiumBorder(),
        minimumSize: const Size(236, 52),
      ),
      icon: const Icon(Icons.storefront_rounded),
      label: Text(
        context.textos.accesoExplorarProductos,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
      ),
    );
  }

  /// El repartidor se registra aparte.
  Widget _enlaceRepartidor() {
    return TextButton.icon(
      onPressed: _repartidor,
      style: TextButton.styleFrom(
        foregroundColor: SurcaFijos.crema,
        // Sobre las hojas: un fondo oscuro suave para que se lea.
        backgroundColor: SurcaFijos.verdeOscuro.withValues(alpha: 0.72),
        minimumSize: const Size(48, 44),
      ),
      icon: const Icon(Icons.pedal_bike_rounded, size: 20),
      label: Text(
        context.textos.accesoRepartidorRegistrate,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
                  fontSize: 60,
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
          context.textos.accesoLema,
          textAlign: TextAlign.center,
          style: frase?.copyWith(fontWeight: FontWeight.w700, fontSize: 20),
        ),
        Text(
          context.textos.accesoSublema,
          textAlign: TextAlign.center,
          style: frase?.copyWith(fontSize: 17),
        ),
      ],
    );
  }

  /// El logo se arma dentro de un círculo crema, para que resalte sobre el
  /// verde.
  Widget _logo(double diametro) =>
      LogoEnCirculo(diametro: diametro, armado: _armado, circulo: _circulo);
}
