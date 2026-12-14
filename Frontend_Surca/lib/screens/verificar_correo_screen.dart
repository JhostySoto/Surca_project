import 'dart:async';

import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/boton_salir.dart';
import '../widgets/formulario_cuenta.dart';
import '../l10n/traductor.dart';

/// Pide abrir el enlace que llegó al correo para activar la cuenta. La pantalla
/// pregunta sola cada pocos segundos y al volver del correo, así que entra sin
/// tocar nada; el botón queda por si se quiere comprobar al momento.
class VerificarCorreoScreen extends StatefulWidget {
  const VerificarCorreoScreen({super.key});

  static const ruta = '/verificar-correo';

  @override
  State<VerificarCorreoScreen> createState() => _VerificarCorreoScreenState();
}

class _VerificarCorreoScreenState extends State<VerificarCorreoScreen>
    with WidgetsBindingObserver {
  static const _espera = 30;

  /// Cada cuánto se pregunta si ya se activó la cuenta.
  static const _cada = Duration(seconds: 3);

  Timer? _reloj;
  Timer? _vigia;
  bool _consultando = false;
  bool _entro = false;
  int _faltan = _espera;
  bool _comprobando = false;
  bool _reenviando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _empezarEspera();
    _vigilar();
  }

  /// Pregunta sola, también si el enlace se abrió en otro equipo.
  void _vigilar() {
    _vigia?.cancel();
    _vigia = Timer.periodic(_cada, (_) => _comprobar(avisar: false));
  }

  @override
  void dispose() {
    _vigia?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _reloj?.cancel();
    super.dispose();
  }

  // Al volver del correo se comprueba sin que la persona toque nada.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) {
      _vigilar();
      _comprobar(avisar: false);
    } else {
      // Con la app en segundo plano no se gastan datos preguntando.
      _vigia?.cancel();
    }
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

  /// Con [avisar] viene del botón: muestra la espera y el motivo si falla. Sin
  /// él es la consulta silenciosa de la propia pantalla.
  Future<void> _comprobar({bool avisar = true}) async {
    if (_entro || _comprobando || (_consultando && !avisar)) return;
    _consultando = true;
    if (avisar) setState(() => _comprobando = true);
    try {
      final listo = await ServicioCuentas.instancia.comprobarVerificacion();
      if (!mounted || _entro) return;
      if (listo) {
        _entro = true;
        _vigia?.cancel();
        final usuario = ServicioCuentas.instancia.usuarioActual;
        if (usuario != null) entrarSegunRol(context, usuario.rol);
        return;
      }
      if (avisar) {
        setState(() => _comprobando = false);
        mostrarError(
          context,
          'Todavía no está activada. Abre el enlace del correo y vuelve aquí.'
              .tr,
        );
      }
    } on ApiException catch (e) {
      if (!mounted || !avisar) return;
      setState(() => _comprobando = false);
      mostrarError(context, e.mensaje);
    } finally {
      _consultando = false;
    }
  }

  Future<void> _reenviar() async {
    if (_reenviando || _faltan > 0) return;
    setState(() => _reenviando = true);
    try {
      await ServicioCuentas.instancia.reenviarVerificacion();
      if (!mounted) return;
      mostrarError(context, 'Listo, te enviamos otro correo.'.tr);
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
          title: Text('Activa tu cuenta'.tr),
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
                    'Revisa tu correo'.tr,
                    textAlign: TextAlign.center,
                    style: tema.headlineSmall!.copyWith(
                      fontFamily: 'NotoSerif',
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Te enviamos un enlace a'.tr,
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
                    'Ábrelo para activar tu cuenta: Surca entra sola en unos '
                            'segundos. Si no lo ves, mira en la carpeta de spam.'
                        .tr,
                    textAlign: TextAlign.center,
                    style: tema.bodyLarge!.copyWith(
                      color: colores.secondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 28),
                  BotonEnviar(
                    texto: 'Ya activé mi cuenta'.tr,
                    enviando: _comprobando,
                    alPulsar: _comprobar,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _faltan > 0 || _reenviando ? null : _reenviar,
                    child: Text(
                      _faltan > 0
                          ? 'Reenviar el correo en {0} s'.trCon([_faltan])
                          : 'Reenviar el correo'.tr,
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
