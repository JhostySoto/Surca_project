import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/google/proveedor_google.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import 'formulario_cuenta.dart';
import 'selector_rol.dart';
import '../l10n/traductor.dart';
import 'estilo_acceso.dart';
import 'logo_google.dart';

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
      if (usuario == null && nueva != null) {
        // Primera vez: se pregunta el tipo de cuenta y se pide aceptar el aviso.
        final rol = await showDialog<Rol>(
          context: context,
          builder: (_) => _DialogoCuentaNueva(correo: nueva.correo),
        );
        if (!mounted) return;
        if (rol == null) {
          await ProveedorGoogle.instancia.salir();
          if (mounted) setState(() => _enviando = false);
          return;
        }
        usuario = await ServicioCuentas.instancia.registrarConGoogle(
          nueva,
          rol,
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
  Widget build(BuildContext context) {
    if (!ProveedorGoogle.instancia.disponible) return const SizedBox.shrink();
    final colores = Theme.of(context).colorScheme;
    final tarjeta = EstiloAcceso.enTarjeta(context);
    final linea = tarjeta ? EstiloAcceso.borde : colores.outlineVariant;
    return Column(
      children: [
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: Divider(color: linea)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                tarjeta ? 'o continúa con'.tr : 'o'.tr,
                style: TextStyle(
                  color: colores.secondary,
                  fontSize: tarjeta ? 13 : 15,
                ),
              ),
            ),
            Expanded(child: Divider(color: linea)),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: tarjeta ? 46 : 56,
          child: OutlinedButton.icon(
            key: const Key('boton_google'),
            onPressed: _enviando ? null : _entrar,
            style: OutlinedButton.styleFrom(
              backgroundColor: tarjeta
                  ? const Color(0xFFFFFFFF)
                  : colores.surfaceContainerLow,
              foregroundColor: tarjeta ? EstiloAcceso.texto : colores.onSurface,
              side: BorderSide(color: tarjeta ? linea : colores.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(tarjeta ? 12 : 18),
              ),
            ),
            icon: _enviando
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : tarjeta
                ? const LogoGoogle()
                : const Icon(Icons.g_mobiledata_rounded, size: 34),
            label: Text(
              ProveedorGoogle.instancia is GoogleSimulado
                  ? 'Continuar con Google (simulado)'.tr
                  : 'Continuar con Google'.tr,
              style: TextStyle(
                fontSize: tarjeta ? 14.5 : 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Para quien entra con Google por primera vez: elige su tipo de cuenta y
/// acepta el aviso de datos personales antes de crear el perfil.
class _DialogoCuentaNueva extends StatefulWidget {
  const _DialogoCuentaNueva({required this.correo});

  final String correo;

  @override
  State<_DialogoCuentaNueva> createState() => _DialogoCuentaNuevaState();
}

class _DialogoCuentaNuevaState extends State<_DialogoCuentaNueva> {
  Rol _rol = Rol.comprador;
  bool _acepta = false;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return AlertDialog(
      backgroundColor: colores.surface,
      title: Text('Crea tu cuenta'.tr),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.correo, style: TextStyle(color: colores.secondary)),
            const SizedBox(height: 14),
            Text('¿Cómo vas a usar Surca?'.tr),
            const SizedBox(height: 8),
            SelectorRol(
              key: const Key('tipo_cuenta_google'),
              detalle: true,
              valor: _rol,
              alCambiar: (rol) => setState(() => _rol = rol),
            ),
            const SizedBox(height: 6),
            CheckboxListTile(
              key: const Key('acepta_aviso_google'),
              value: _acepta,
              onChanged: (v) => setState(() => _acepta = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text('Acepto el aviso de datos personales'.tr),
            ),
            TextButton(
              onPressed: () => verAvisoDatos(context),
              child: Text('Leer el aviso'.tr),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancelar'.tr),
        ),
        FilledButton(
          onPressed: _acepta ? () => Navigator.of(context).pop(_rol) : null,
          child: Text('Crear cuenta'.tr),
        ),
      ],
    );
  }
}
