import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tema_app.dart';
import '../theme/app_theme.dart';
import '../widgets/aviso_flotante.dart';
import '../widgets/amplio/puerta_corrediza.dart';
import '../widgets/cabecera_acceso.dart';
import '../widgets/estilo_acceso.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/formulario_ingreso.dart';
import '../widgets/formulario_registro.dart';
import '../widgets/selector_acceso.dart';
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
    duration: const Duration(milliseconds: 360),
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
    setState(() => _enRegistro = registro);
    if (MediaQuery.disableAnimationsOf(context)) {
      _cambio.value = registro ? 1 : 0;
      return;
    }
    // En computadora corre la puerta; los campos ya están detrás.
    final puerta = RielCatalogo.deComputadora(context);
    // En el teléfono los campos nuevos entran de inmediato, sin esperar a que
    // salgan los otros.
    if (!puerta) _entrada.forward(from: 0);
    _cambio.animateTo(
      registro ? 1 : 0,
      duration: Duration(milliseconds: puerta ? 700 : 300),
    );
  }

  /// En el teléfono: el interruptor, los dos formularios y el acceso del
  /// repartidor.
  Widget _contenido() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SelectorAcceso(
        avance: _cambio,
        registro: _enRegistro,
        alCambiar: _cambiar,
      ),
      const SizedBox(height: 14),
      AnimatedSize(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        // Sin recorte, para que los campos no se corten al
        // deslizarse.
        clipBehavior: Clip.none,
        // Los dos formularios siguen vivos para no borrar lo
        // escrito. Solo se reconstruyen al cambiar de lado, no en
        // cada cuadro.
        child: Stack(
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
      ),
      const SizedBox(height: 8),
      const Divider(height: 8),
      Text(
        context.textos.accesoQuieresRepartir,
        style: const TextStyle(fontSize: 14, color: ColoresMarca.marron),
      ),
      // El repartidor tiene su propio registro. Va en una sola línea: si el
      // texto no cabe (el español es más largo) se achica en vez de partirse.
      TextButton(
        onPressed: _repartidor,
        style: TextButton.styleFrom(
          foregroundColor: EstiloAcceso.verde,
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pedal_bike_rounded, size: 20),
              const SizedBox(width: 8),
              Text(
                context.textos.accesoRegistroRepartidor,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 15,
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

  /// El lado de entrar, en computadora.
  Widget _ladoIngreso() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const TituloAcceso(registro: false, sencillo: true),
      const SizedBox(height: 18),
      FormularioIngreso(key: _ingreso, presencia: kAlwaysCompleteAnimation),
      const SizedBox(height: 14),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.two_wheeler_rounded,
            size: 18,
            color: EstiloAcceso.marron,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              context.textos.accesoQuieresRepartir,
              style: const TextStyle(fontSize: 13, color: ColoresMarca.marron),
            ),
          ),
        ],
      ),
      TextButton(
        onPressed: _repartidor,
        style: TextButton.styleFrom(
          foregroundColor: EstiloAcceso.verde,
          minimumSize: const Size(48, 32),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          context.textos.accesoRegistroRepartidor,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  /// El lado de crear cuenta, en computadora.
  Widget _ladoRegistro() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const TituloAcceso(registro: true, sencillo: true),
      const SizedBox(height: 16),
      FormularioRegistro(key: _registro, presencia: kAlwaysCompleteAnimation),
    ],
  );

  /// En el teléfono: la cabecera con el logo y debajo los campos.
  Widget _angosto() => SafeArea(
    child: Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              CabeceraAcceso(
                avance: _cambio,
                registro: _enRegistro,
                conVolver: widget.conVolver,
              ),
              Centrado(
                ancho: 520,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _contenido(),
                ),
              ),
            ],
          ),
        ),
        const Positioned(top: 8, right: 8, child: BotonIdioma()),
      ],
    ),
  );

  /// En computadora: sobre crema liso, una tarjeta ancha con la puerta
  /// corrediza.
  Widget _amplio() {
    final ventana = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: SurcaFijos.crema)),
        SafeArea(
          child: Center(
            child: SizedBox(
              width: math.min(900, ventana.width - 48),
              height: math.min(660, ventana.height - 32),
              child: Material(
                color: ColoresMarca.blanco,
                elevation: 12,
                shadowColor: SurcaFijos.marron.withValues(alpha: .4),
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
        const Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: Padding(padding: EdgeInsets.all(8), child: BotonIdioma()),
          ),
        ),
        if (widget.conVolver)
          const Positioned(
            left: 8,
            top: 8,
            child: SafeArea(child: BackButton(color: ColoresMarca.verdeOscuro)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sin barra arriba: los íconos del sistema van oscuros sobre el crema.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: ColoresMarca.transparente,
      ),
      child: Scaffold(
        body: RielCatalogo.deComputadora(context) ? _amplio() : _angosto(),
      ),
    );
  }
}
