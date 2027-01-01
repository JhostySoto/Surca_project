import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tema_app.dart';
import '../widgets/aviso_flotante.dart';
import '../widgets/amplio/fondo_enredaderas.dart';
import '../widgets/amplio/puerta_corrediza.dart';
import '../widgets/catalogo/cabecera_catalogo.dart';
import '../widgets/cabecera_acceso.dart';
import '../widgets/estilo_acceso.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/formulario_ingreso.dart';
import '../widgets/formulario_registro.dart';
import '../widgets/selector_acceso.dart';
import '../widgets/surca_logo.dart';
import '../widgets/ancho_maximo.dart';
import 'registro_repartidor_screen.dart';
import '../widgets/boton_idioma.dart';
import '../l10n/textos.dart';

/// Acceso a la cuenta: un interruptor cambia entre iniciar sesión (lo que sale
/// primero) y crear cuenta, sin salir de la pantalla.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.registro = false, this.conVolver = false});

  /// Para abrir directo en "Crear cuenta".
  final bool registro;

  /// Flecha para regresar a lo que se estaba mirando. Desde la bienvenida no
  /// hace falta.
  final bool conVolver;

  static const ruta = '/ingresar';

  /// La misma pantalla, abierta directo en "Crear cuenta".
  static const rutaRegistro = '/registrar';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  /// Mueve el interruptor y el logo: 0 es ingreso y 1 es registro.
  late final AnimationController _cambio = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: widget.registro ? 1 : 0,
  );

  /// Entrada de los campos. Empieza completa porque el ingreso ya está puesto.
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );

  late bool _enRegistro = widget.registro;

  /// Conservan lo escrito si la ventana cambia de tamaño.
  final _ingreso = GlobalKey();
  final _registro = GlobalKey();

  @override
  void dispose() {
    _cambio.dispose();
    _entrada.dispose();
    super.dispose();
  }

  void _cambiar(bool registro) {
    if (registro == _enRegistro) return;
    FocusScope.of(context).unfocus();
    quitarAviso();
    setState(() {
      _enRegistro = registro;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _cambio.value = registro ? 1 : 0;
      return;
    }
    // En computadora corre la puerta; los campos ya están detrás.
    final puerta = RielCatalogo.deComputadora(context);
    // Los campos nuevos entran de inmediato, sin esperar a que salgan los
    // otros. En computadora van al paso de la puerta que los descubre.
    _entrada.duration = puerta
        ? PuertaCorrediza.duracion
        : const Duration(milliseconds: 220);
    _entrada.forward(from: 0);
    _cambio.animateTo(
      registro ? 1 : 0,
      duration: puerta
          ? PuertaCorrediza.duracion
          : const Duration(milliseconds: 300),
      curve: puerta ? PuertaCorrediza.curva : Curves.linear,
    );
  }

  /// En el teléfono: el interruptor, los dos formularios y el acceso del
  /// repartidor.
  ///
  /// `holgura` es el alto que sobra en la pantalla: se reparte entre los
  /// bloques para que no quede todo arriba y un vacío abajo.
  Widget _contenido(double holgura) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SelectorAcceso(
        avance: _cambio,
        registro: _enRegistro,
        alCambiar: _cambiar,
      ),
      SizedBox(height: 10 + holgura * .2),
      // Los dos formularios siguen vivos para no borrar lo escrito. El alto
      // cambia de una vez: animarlo redibujaba todo en cada cuadro.
      Stack(
        children: [
          Offstage(
            offstage: _enRegistro,
            child: FormularioIngreso(key: _ingreso, presencia: _entrada),
          ),
          Offstage(
            offstage: !_enRegistro,
            child: FormularioRegistro(key: _registro, presencia: _entrada),
          ),
        ],
      ),
      SizedBox(height: 10 + holgura * .1),
      Text(
        context.textos.accesoQuieresRepartir,
        style: TextStyle(fontSize: 13, color: EstiloAcceso.de(context).marron),
      ),
      // El repartidor tiene su propio registro. Va en una sola línea: si el
      // texto no cabe (el español es más largo) se achica en vez de partirse.
      const SizedBox(height: 4),
      FilledButton(
        onPressed: _repartidor,
        style: FilledButton.styleFrom(
          backgroundColor: EstiloAcceso.de(context).verde,
          foregroundColor: EstiloAcceso.de(context).sobreVerde,
          shape: const StadiumBorder(),
          minimumSize: const Size(48, 32),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pedal_bike_rounded, size: 16),
              const SizedBox(width: 6),
              Text(
                context.textos.accesoRegistroRepartidor,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  void _repartidor() =>
      Navigator.of(context).pushNamed(RegistroRepartidorScreen.ruta);

  /// El lado de entrar, en computadora: todo al centro.
  Widget _ladoIngreso() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SurcaLogo(width: 76),
      const SizedBox(height: 10),
      const TituloAcceso(registro: false, sencillo: true),
      const SizedBox(height: 20),
      // Solo se mueve el lado al que se llega; el otro queda quieto mientras
      // la puerta lo tapa.
      FormularioIngreso(
        key: _ingreso,
        presencia: _enRegistro ? kAlwaysCompleteAnimation : _entrada,
      ),
      const SizedBox(height: 14),
      // Siempre en dos líneas, para que se vea igual en español y en inglés.
      Text(
        context.textos.accesoQuieresRepartir,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13,
          color: EstiloAcceso.de(context).textoSuave,
        ),
      ),
      TextButton(
        onPressed: _repartidor,
        style: TextButton.styleFrom(
          foregroundColor: EstiloAcceso.de(context).marron,
          minimumSize: const Size(48, 32),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          context.textos.accesoRegistroRepartidor,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  /// El lado de crear cuenta, en computadora.
  Widget _ladoRegistro() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const TituloAcceso(registro: true, sencillo: true),
      const SizedBox(height: 16),
      FormularioRegistro(
        key: _registro,
        presencia: _enRegistro ? _entrada : kAlwaysCompleteAnimation,
      ),
    ],
  );

  /// En el teléfono: la cabecera con el logo y debajo los campos, entre las
  /// enredaderas.
  Widget _angosto() {
    final ventana = MediaQuery.sizeOf(context);
    final paleta = EstiloAcceso.de(context);
    // El alto de la ventana, no el que deja el teclado, para que nada salte al
    // escribir. El ingreso ocupa unos 600 puntos y el registro unos 700.
    final alto = ventana.height - MediaQuery.paddingOf(context).vertical;
    // El margen de arriba es igual en los dos, así el logo no se mueve al
    // cambiar de pestaña.
    final arriba = ((alto - 740) * .5).clamp(0.0, 24.0);
    final holgura = (alto - (_enRegistro ? 750 : 672) - arriba).clamp(
      0.0,
      _enRegistro ? 40.0 : 150.0,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // Con el alto de toda la pantalla: así no se vuelven a sembrar cuando
        // sale el teclado.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: ventana.height,
          child: FondoEnredaderas(
            oscuro: Theme.of(context).brightness == Brightness.dark,
            compacto: true,
            color: paleta.fondo,
          ),
        ),
        SafeArea(
          // El formulario se desplaza solo entre las enredaderas de arriba y
          // de abajo.
          child: Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 34),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(
                children: [
                  SizedBox(height: arriba),
                  CabeceraAcceso(
                    separacion: holgura * .2,
                    registro: _enRegistro,
                    conVolver: widget.conVolver,
                    botones: const [
                      BotonModoOscuro(medida: medidaBotonCabecera),
                      SizedBox(width: 8),
                      BotonIdioma(medida: medidaBotonCabecera),
                    ],
                  ),
                  Centrado(
                    ancho: 520,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: _contenido(holgura),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// En computadora: sobre crema liso, una tarjeta con dos cajas iguales, el
  /// formulario y el paisaje.
  Widget _amplio() {
    final ventana = MediaQuery.sizeOf(context);
    final paleta = EstiloAcceso.de(context);
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: FondoEnredaderas(oscuro: oscuro, color: paleta.fondo),
        ),
        SafeArea(
          child: Center(
            child: SizedBox(
              width: math.min(920, ventana.width - 48),
              height: math.min(664, ventana.height - 32),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4D14260F),
                      blurRadius: 48,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: Material(
                  color: paleta.tarjeta,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: PuertaCorrediza(
                    avance: _cambio,
                    ingreso: _ladoIngreso(),
                    registro: _ladoRegistro(),
                    alCambiar: _cambiar,
                  ),
                ),
              ),
            ),
          ),
        ),
        const Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BotonModoOscuro(medida: medidaBotonCabecera),
                  SizedBox(width: 8),
                  BotonIdioma(),
                ],
              ),
            ),
          ),
        ),
        if (widget.conVolver)
          Positioned(
            left: 8,
            top: 8,
            child: SafeArea(child: BackButton(color: paleta.verde)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (RielCatalogo.deComputadora(context)) {
      return Scaffold(body: _amplio());
    }
    // Sin barra arriba: los íconos del sistema contrastan con el fondo.
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (oscuro ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: ColoresMarca.transparente),
      child: Scaffold(
        backgroundColor: EstiloAcceso.de(context).fondo,
        body: _angosto(),
      ),
    );
  }
}
