import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../screens/catalogo_screen.dart';
import '../screens/mi_catalogo_screen.dart';
import '../screens/welcome_screen.dart';
import '../theme/app_theme.dart';

/// Lleva a la pantalla principal según el tipo de cuenta, dejando la bienvenida
/// debajo para poder volver.
void entrarSegunRol(BuildContext context, Rol rol) {
  Navigator.of(context).pushNamedAndRemoveUntil(
    rol == Rol.productor ? MiCatalogoScreen.ruta : CatalogoScreen.ruta,
    (ruta) => ruta.settings.name == WelcomeScreen.ruta,
  );
}

/// Campo de texto con el estilo de los formularios de la app.
InputDecoration decoracionCampo(
  String etiqueta, {
  Widget? sufijo,
  String? ayuda,
}) {
  return InputDecoration(
    labelText: etiqueta,
    helperText: ayuda,
    suffixIcon: sufijo,
    filled: true,
    fillColor: SurcaColors.blanco,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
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
        'Contraseña',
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
  });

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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: enviando
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            : Text(texto, style: const TextStyle(fontSize: 19)),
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
        'Usaremos tu nombre y tu correo solo para manejar tu cuenta y tus '
        'pedidos en Surca. Según la Ley de Protección de Datos Personales '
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
