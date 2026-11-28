import 'package:flutter/material.dart';

import '../widgets/formulario_ingreso.dart';
import '../widgets/formulario_registro.dart';
import '../widgets/selector_acceso.dart';
import '../widgets/surca_logo.dart';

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
    final tema = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              // En el registro el logo se achica para dar espacio.
              AnimatedBuilder(
                animation: _cambio,
                builder: (context, _) => SurcaLogo(
                  width: 140 - 40 * Curves.easeInOut.transform(_cambio.value),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                // El título anterior se va antes de que llegue el nuevo.
                switchInCurve: const Interval(0.4, 1, curve: Curves.easeOut),
                switchOutCurve: const Interval(0.5, 1),
                transitionBuilder: (child, animacion) => FadeTransition(
                  opacity: animacion,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(animacion),
                    child: child,
                  ),
                ),
                child: Text(
                  _enRegistro ? 'Únete a Surca' : 'Hola de nuevo',
                  key: ValueKey(_enRegistro),
                  style: tema.headlineMedium,
                ),
              ),
              const SizedBox(height: 20),
              SelectorAcceso(
                avance: _cambio,
                registro: _enRegistro,
                alCambiar: _cambiar,
              ),
              const SizedBox(height: 24),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                // Sin recorte, para que los campos no se corten al deslizarse.
                clipBehavior: Clip.none,
                // Los dos formularios siguen vivos para no borrar lo escrito.
                // Solo se reconstruyen al cambiar de lado, no en cada cuadro.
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
      ),
    );
  }
}
