import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/google/proveedor_google.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import 'formulario_cuenta.dart';
import 'estilo_acceso.dart';
import 'logo_google.dart';
import '../l10n/textos.dart';
import '../l10n/traductor.dart';
import '../screens/documento_legal_screen.dart';
import '../legal/documentos.dart';

/// Separador "o" y botón para continuar con Google. No aparece si Google no
/// está disponible en este teléfono.
class BotonGoogle extends StatefulWidget {
  const BotonGoogle({super.key});

  @override
  State<BotonGoogle> createState() => _BotonGoogleState();
}

class _BotonGoogleState extends State<BotonGoogle> {
  bool _enviando = false;

  Future<void> _entrar() async {
    if (_enviando) return;
    setState(() => _enviando = true);
    try {
      final resultado = await ServicioCuentas.instancia.entrarConGoogle();
      if (!mounted) return;
      if (resultado == null) {
        setState(() => _enviando = false);
        return;
      }
      var usuario = resultado.usuario;
      final nueva = resultado.nueva;
      // Quien entra con Google sin tener cuenta queda como comprador. Para
      // vender hay que registrarse como productor con otro correo.
      if (usuario == null && nueva != null) {
        usuario = await ServicioCuentas.instancia.registrarConGoogle(
          nueva,
          Rol.comprador,
        );
        if (!mounted) return;
      }
      if (usuario != null) entrarSegunRol(context, usuario.rol);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      mostrarError(context, e.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: ProveedorGoogle.actual,
    builder: (context, google, _) => _contenido(context, google),
  );

  Widget _contenido(BuildContext context, ProveedorGoogle google) {
    if (!google.disponible) return const SizedBox.shrink();
    final colores = Theme.of(context).colorScheme;
    final tarjeta = EstiloAcceso.enTarjeta(context);
    final linea = tarjeta
        ? EstiloAcceso.de(context).borde
        : colores.outlineVariant;
    return Column(
      children: [
        SizedBox(height: tarjeta ? 14 : 8),
        Row(
          children: [
            Expanded(child: Divider(color: linea)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                tarjeta
                    ? context.textos.accesoOContinuaCon
                    : context.textos.accesoO,
                style: TextStyle(
                  color: colores.secondary,
                  fontSize: tarjeta ? 13 : 15,
                ),
              ),
            ),
            Expanded(child: Divider(color: linea)),
          ],
        ),
        SizedBox(height: tarjeta ? 14 : 8),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton.icon(
            key: const Key('boton_google'),
            onPressed: _enviando ? null : _entrar,
            style: OutlinedButton.styleFrom(
              backgroundColor: tarjeta
                  ? EstiloAcceso.de(context).tarjeta
                  : Theme.of(context).brightness == Brightness.light
                  ? Colors.white
                  : colores.surfaceContainerLow,
              foregroundColor: tarjeta
                  ? EstiloAcceso.de(context).texto
                  : colores.onSurface,
              side: BorderSide(color: linea),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(tarjeta ? 8 : 30),
              ),
            ),
            icon: _enviando
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : const LogoGoogle(),
            label: Text(
              google is GoogleSimulado
                  ? context.textos.accesoGoogleSimulado
                  : context.textos.accesoGoogle,
              style: TextStyle(
                fontSize: tarjeta ? 14.5 : 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const _AvisoGoogle(),
      ],
    );
  }
}

/// Aviso bajo el botón, con el enlace a los términos.
class _AvisoGoogle extends StatefulWidget {
  const _AvisoGoogle();

  @override
  State<_AvisoGoogle> createState() => _AvisoGoogleState();
}

class _AvisoGoogleState extends State<_AvisoGoogle> {
  late final _terminos = TapGestureRecognizer()
    ..onTap = () => DocumentoLegalScreen.abrir(context, TipoLegal.terminos);
  @override
  void dispose() {
    _terminos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    TextSpan enlace(String texto, TapGestureRecognizer alTocar) => TextSpan(
      text: texto,
      style: TextStyle(
        color: colores.primary,
        decoration: TextDecoration.underline,
      ),
      recognizer: alTocar,
    );
    return Text.rich(
      key: const Key('aviso_google'),
      textAlign: TextAlign.center,
      TextSpan(
        style: TextStyle(fontSize: 12, color: colores.secondary),
        children: [
          TextSpan(text: 'Aceptas los '.tr),
          enlace(context.textos.legalTerminos, _terminos),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
