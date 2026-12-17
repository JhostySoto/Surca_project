import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/google/proveedor_google.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import 'formulario_cuenta.dart';
import 'selector_rol.dart';
import 'estilo_acceso.dart';
import 'logo_google.dart';
import '../l10n/textos.dart';
import 'legal/texto_aceptacion.dart';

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
                  ? context.textos.accesoGoogleSimulado
                  : context.textos.accesoGoogle,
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
  /// Rojo medio del botón Cancelar.
  static const _rojo = Color(0xFFB5524A);

  Rol _rol = Rol.comprador;
  bool _acepta = false;

  bool _resaltado(Set<WidgetState> estados) =>
      estados.contains(WidgetState.hovered) ||
      estados.contains(WidgetState.pressed);

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final textos = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: colores.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      // En pantallas anchas (web) queda como un cuadro al centro; en el
      // teléfono sigue ocupando el ancho disponible.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Encabezado centrado: título, correo y la pregunta.
              Text(
                context.textos.accesoCreaTuCuenta,
                textAlign: TextAlign.center,
                style: textos.headlineSmall!.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.correo,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: colores.secondary),
              ),
              const SizedBox(height: 18),
              Text(
                context.textos.accesoComoUsar,
                textAlign: TextAlign.center,
                style: textos.titleMedium!.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: colores.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              SelectorRol(
                key: const Key('tipo_cuenta_google'),
                detalle: true,
                valor: _rol,
                alCambiar: (rol) => setState(() => _rol = rol),
              ),
              const SizedBox(height: 14),
              // Casilla y su texto juntos; todo el renglón se puede tocar.
              InkWell(
                key: const Key('acepta_aviso_google'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _acepta = !_acepta),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _acepta,
                        onChanged: (v) => setState(() => _acepta = v ?? false),
                      ),
                      Expanded(child: const TextoAceptacion(tamano: 15)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Primero la acción principal y debajo, separada, la salida.
              // Van centrados y cortos, no a todo el ancho del cuadro.
              Center(
                child: FilledButton(
                  onPressed: _acepta
                      ? () => Navigator.of(context).pop(_rol)
                      : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(260, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    context.textos.accesoCrearCuenta,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  // Al pasar el mouse se pinta de rojo para avisar que sale.
                  style:
                      TextButton.styleFrom(
                        minimumSize: const Size(260, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ).copyWith(
                        backgroundColor: WidgetStateProperty.resolveWith(
                          (estados) => _resaltado(estados) ? _rojo : null,
                        ),
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (estados) =>
                              _resaltado(estados) ? Colors.white : null,
                        ),
                      ),
                  child: Text(
                    context.textos.cancelar,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
