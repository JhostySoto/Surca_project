import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tema_app.dart';
import '../theme/app_theme.dart';
import '../widgets/amplio/fondo_valle.dart';
import '../widgets/cabecera_acceso.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/logo_en_circulo.dart';
import '../widgets/formulario_ingreso.dart';
import '../widgets/formulario_registro.dart';
import '../widgets/selector_acceso.dart';
import '../widgets/ancho_maximo.dart';
import 'registro_repartidor_screen.dart';
import '../l10n/traductor.dart';
import '../widgets/boton_idioma.dart';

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

  /// Conserva lo escrito si la ventana cambia de tamaño.
  final _formularios = GlobalKey();

  @override
  void dispose() {
    _cambio.dispose();
    _entrada.dispose();
    super.dispose();
  }

  void _cambiar(bool registro) {
    if (registro == _enRegistro) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _enRegistro = registro);
    if (MediaQuery.disableAnimationsOf(context)) {
      _cambio.value = registro ? 1 : 0;
      return;
    }
    // Los campos nuevos entran de inmediato, sin esperar a que salgan los otros.
    _entrada.forward(from: 0);
    if (registro) {
      _cambio.forward();
    } else {
      _cambio.reverse();
    }
  }

  /// El interruptor, los dos formularios y el acceso del repartidor.
  Widget _contenido() => Column(
    key: _formularios,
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
              child: FormularioIngreso(presencia: _entrada),
            ),
            Offstage(
              offstage: !_enRegistro,
              child: FormularioRegistro(presencia: _entrada),
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      const Divider(height: 8),
      Text(
        '¿Quieres repartir con nosotros?'.tr,
        style: const TextStyle(fontSize: 14, color: ColoresMarca.marron),
      ),
      // El repartidor tiene su propio registro.
      TextButton.icon(
        onPressed: () =>
            Navigator.of(context).pushNamed(RegistroRepartidorScreen.ruta),
        style: TextButton.styleFrom(
          foregroundColor: ColoresMarca.marron,
          minimumSize: const Size(48, 40),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: const Icon(Icons.pedal_bike_rounded),
        label: Text('Registrarme como repartidor'.tr),
      ),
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

  /// En computadora: el valle de fondo y todo dentro de una tarjeta, con el
  /// logo montado sobre su borde.
  Widget _amplio() {
    const diametro = 92.0;
    return Stack(
      children: [
        const Positioned.fill(child: FondoValle()),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  TituloAcceso(registro: _enRegistro),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 440,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: diametro / 2),
                          child: Material(
                            color: SurcaFijos.crema,
                            elevation: 10,
                            shadowColor: SurcaFijos.marron.withValues(
                              alpha: .35,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                              side: const BorderSide(color: Color(0xFFDDD6C4)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                diametro / 2 + 6,
                                22,
                                6,
                              ),
                              child: _contenido(),
                            ),
                          ),
                        ),
                        const LogoEnCirculo(diametro: diametro),
                      ],
                    ),
                  ),
                ],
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
