import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../models/usuario.dart';
import '../screens/catalogo_screen.dart';
import '../screens/mi_catalogo_screen.dart';
import '../screens/welcome_screen.dart';

/// Lleva a la pantalla principal según el tipo de cuenta, dejando la bienvenida
/// debajo para poder volver.
void entrarSegunRol(BuildContext context, Rol rol) {
  Navigator.of(context).pushNamedAndRemoveUntil(
    rol == Rol.productor ? MiCatalogoScreen.ruta : CatalogoScreen.ruta,
    (ruta) => ruta.settings.name == WelcomeScreen.ruta,
  );
}

/// Borde fino de los campos en las pantallas de entrada, siempre claras.
const bordeCampoClaro = ColoresMarca.bordeCampo;

/// Campo de texto con el estilo de los formularios de la app.
InputDecoration decoracionCampo(
  BuildContext context,
  String etiqueta, {
  Widget? sufijo,
  String? ayuda,
  IconData? icono,
  bool siempreClaro = false,
}) {
  return InputDecoration(
    labelText: etiqueta,
    helperText: ayuda,
    prefixIcon: icono == null ? null : Icon(icono),
    suffixIcon: sufijo,
    filled: true,
    fillColor: siempreClaro
        ? ColoresMarca.blanco
        : Theme.of(context).colorScheme.surfaceContainerLow,
    // Con ícono (ingreso y registro) los campos van algo más bajos.
    contentPadding: icono == null
        ? null
        : const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: siempreClaro
            ? bordeCampoClaro
            : Theme.of(context).colorScheme.outline,
      ),
    ),
  );
}

/// Campo de contraseña con el botón para verla u ocultarla.
class CampoContrasena extends StatefulWidget {
  const CampoContrasena({
    super.key,
    required this.controlador,
    required this.validar,
    this.ayuda,
  });

  final TextEditingController controlador;
  final String? Function(String?) validar;
  final String? ayuda;

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      obscureText: _oculta,
      validator: widget.validar,
      decoration: decoracionCampo(
        context,
        siempreClaro: true,
        'Contraseña',
        icono: Icons.lock_outline_rounded,
        ayuda: widget.ayuda,
        sufijo: IconButton(
          tooltip: _oculta ? 'Ver contraseña' : 'Ocultar contraseña',
          icon: Icon(
            _oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _oculta = !_oculta),
        ),
      ),
    );
  }
}

/// Valida que el correo tenga una forma correcta.
String? validarCorreo(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Escribe tu correo';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texto)) {
    return 'Revisa tu correo';
  }
  return null;
}

/// Botón principal que muestra un indicador mientras se envía.
class BotonEnviar extends StatelessWidget {
  const BotonEnviar({
    super.key,
    required this.texto,
    required this.enviando,
    required this.alPulsar,
    this.icono,
  });

  /// Ícono a la derecha del texto.
  final IconData? icono;
  final String texto;
  final bool enviando;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: FilledButton(
        onPressed: enviando ? null : alPulsar,
        style: FilledButton.styleFrom(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: enviando
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      texto,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (icono != null) ...[
                    const SizedBox(width: 10),
                    Icon(icono),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Explica qué se hace con los datos personales.
void verAvisoDatos(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Tus datos personales'),
      content: const Text(
        'Usaremos tu nombre, tu correo y, si los escribes, tu teléfono y tu '
        'sector solo para manejar tu cuenta y tus pedidos en Surca. Según la Ley de Protección de Datos Personales '
        'puedes pedir verlos, corregirlos o eliminarlos.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}

/// Muestra un error en la parte baja de la pantalla.
void mostrarError(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensaje)));
}
