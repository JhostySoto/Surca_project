import 'dart:async';

import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/boton_salir.dart';
import '../widgets/formulario_cuenta.dart';

/// Pide abrir el enlace que llegó al correo para activar la cuenta. Al volver
/// del correo se comprueba sola; también se puede tocar el botón.
class VerificarCorreoScreen extends StatefulWidget {
  const VerificarCorreoScreen({super.key});

  static const ruta = '/verificar-correo';

  @override
  State<VerificarCorreoScreen> createState() => _VerificarCorreoScreenState();
}

class _VerificarCorreoScreenState extends State<VerificarCorreoScreen>
    with WidgetsBindingObserver {
  static const _espera = 30;

  Timer? _reloj;
  int _faltan = _espera;
  bool _comprobando = false;
  bool _reenviando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _empezarEspera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _reloj?.cancel();
    super.dispose();
  }

  // Al volver del correo se comprueba sin que la persona toque nada.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _comprobar(avisar: false);
  }

  /// Evita pedir correos sin parar: Firebase también los limita.
  void _empezarEspera() {
    _reloj?.cancel();
    setState(() => _faltan = _espera);
    _reloj = Timer.periodic(const Duration(seconds: 1), (reloj) {
      if (!mounted) return;
      setState(() => _faltan--);
      if (_faltan <= 0) reloj.cancel();
    });
  }

  Future<void> _comprobar({bool avisar = true}) async {
    if (_comprobando) return;
    setState(() => _comprobando = true);
    try {
      final listo = await ServicioCuentas.instancia.comprobarVerificacion();
      if (!mounted) return;
      if (listo) {
        final usuario = ServicioCuentas.instancia.usuarioActual;
        if (usuario != null) entrarSegunRol(context, usuario.rol);
        return;
      }
      setState(() => _comprobando = false);
      if (avisar) {
        mostrarError(
          context,
          'Todavía no está activada. Abre el enlace del correo y vuelve aquí.',
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _comprobando = false);
      if (avisar) mostrarError(context, e.mensaje);
    }
  }

  Future<void> _reenviar() async {
    if (_reenviando || _faltan > 0) return;
    setState(() => _reenviando = true);
    try {
      await ServicioCuentas.instancia.reenviarVerificacion();
      if (!mounted) return;
      mostrarError(context, 'Listo, te enviamos otro correo.');
      _empezarEspera();
    } on ApiException catch (e) {
      if (!mounted) return;
      mostrarError(context, e.mensaje);
    }
    if (mounted) setState(() => _reenviando = false);
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final correo = ServicioCuentas.instancia.usuarioActual?.correo ?? '';
    return PopScope(
      // No se sigue sin activar la cuenta: se activa o se sale.
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Activa tu cuenta'),
          actions: const [BotonSalir()],
        ),
        body: AnchoMaximo(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                children: [
                  Icon(
                    Icons.mark_email_unread_outlined,
                    size: 84,
                    color: colores.primary,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Revisa tu correo',
                    textAlign: TextAlign.center,
                    style: tema.headlineSmall!.copyWith(
                      fontFamily: 'NotoSerif',
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Te enviamos un enlace a',
                    textAlign: TextAlign.center,
                    style: tema.bodyLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    correo,
                    textAlign: TextAlign.center,
                    style: tema.titleMedium!.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ábrelo para activar tu cuenta y vuelve a Surca. Si no lo '
                    'ves, mira también en la carpeta de spam.',
                    textAlign: TextAlign.center,
                    style: tema.bodyLarge!.copyWith(
                      color: colores.secondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 28),
                  BotonEnviar(
                    texto: 'Ya activé mi cuenta',
                    enviando: _comprobando,
                    alPulsar: _comprobar,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _faltan > 0 || _reenviando ? null : _reenviar,
                    child: Text(
                      _faltan > 0
                          ? 'Reenviar el correo en $_faltan s'
                          : 'Reenviar el correo',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
