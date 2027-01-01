import 'dart:async';

import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/repartidor/colores_registro.dart';
import '../widgets/tarjeta_espera.dart';
import '../l10n/textos.dart';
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
        mostrarError(context, context.textos.accesoSinActivar);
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
      mostrarError(context, context.textos.accesoCorreoReenviado);
      _empezarEspera();
    } on ApiException catch (e) {
      if (!mounted) return;
      mostrarError(context, e.mensaje);
    }
    if (mounted) setState(() => _reenviando = false);
  }

  @override
  Widget build(BuildContext context) {
    final correo = ServicioCuentas.instancia.usuarioActual?.correo ?? '';
    const normal = TextStyle(
      fontSize: 13.5,
      height: 1.45,
      color: ColoresRegistro.suave,
    );
    final reenviar = _faltan > 0 || _reenviando ? null : _reenviar;
    return PopScope(
      // No se sigue sin activar la cuenta: se activa o se sale.
      canPop: false,
      child: PantallaEspera(
        hijos: [
          const DibujoEspera.correo(),
          const SizedBox(height: 16),
          Text(
            context.textos.accesoRevisaCorreo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'NotoSerif',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: ColoresRegistro.verde,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Te enviamos un enlace de activación para completar tu registro.'
                .tr,
            textAlign: TextAlign.center,
            style: normal,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F7),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ColoresRegistro.borde),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.mail_outline_rounded,
                  size: 20,
                  color: ColoresRegistro.verde,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    correo,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ColoresRegistro.texto,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            context.textos.accesoAbreCorreo,
            textAlign: TextAlign.center,
            style: normal,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _comprobando ? null : _comprobar,
            style: FilledButton.styleFrom(
              backgroundColor: ColoresRegistro.verde,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: _comprobando
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: Text(context.textos.accesoYaActive)),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('¿No recibiste el correo?'.tr, style: normal),
              TextButton.icon(
                onPressed: reenviar,
                style: TextButton.styleFrom(
                  foregroundColor: ColoresRegistro.verde,
                ),
                // El aro se va llenando mientras corre la espera.
                icon: _faltan > 0
                    ? SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: ColoresRegistro.suave,
                          value: 1 - _faltan / _espera,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  _faltan > 0
                      ? context.textos.accesoReenviarEn(_faltan)
                      : context.textos.accesoReenviar,
                  style: const TextStyle(fontSize: 13.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
