import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tema_app.dart';
import '../widgets/cabecera_acceso.dart';
import '../widgets/formulario_ingreso.dart';
import '../widgets/formulario_registro.dart';
import '../widgets/selector_acceso.dart';

/// Acceso a la cuenta: un interruptor cambia entre iniciar sesión (lo que sale
/// primero) y crear cuenta, sin salir de la pantalla.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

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
  );

  /// Entrada de los campos. Empieza completa porque el ingreso ya está puesto.
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );

  bool _enRegistro = false;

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

  @override
  Widget build(BuildContext context) {
    // Sin barra arriba: los íconos del sistema van oscuros sobre el crema.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: ColoresMarca.transparente,
      ),
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                CabeceraAcceso(avance: _cambio, registro: _enRegistro),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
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
                    ],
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
