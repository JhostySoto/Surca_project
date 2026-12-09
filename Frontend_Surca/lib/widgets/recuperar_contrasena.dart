import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/nube/nube.dart';
import '../tema/tema_app.dart';
import '../data/servicio_cuentas.dart';
import 'formulario_cuenta.dart';

/// Pide el correo para recuperar la contraseña. Sin Firebase es una SIMULACIÓN:
/// no se envía ningún correo y se dice claramente.
void recuperarContrasena(BuildContext context, {String correo = ''}) {
  showDialog<void>(
    context: context,
    builder: (_) => _DialogoRecuperar(correo: correo),
  );
}

const _notaDemostracion = 'Demostración: todavía no se envían correos.';
const _notaEnviado = 'Revisa también la carpeta de correo no deseado.';

class _DialogoRecuperar extends StatefulWidget {
  const _DialogoRecuperar({required this.correo});

  final String correo;

  @override
  State<_DialogoRecuperar> createState() => _DialogoRecuperarState();
}

class _DialogoRecuperarState extends State<_DialogoRecuperar> {
  final _formulario = GlobalKey<FormState>();
  late final _correo = TextEditingController(text: widget.correo);
  bool _enviando = false;
  bool _enviado = false;

  @override
  void dispose() {
    _correo.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      await ServicioCuentas.instancia.pedirRecuperacion(_correo.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      mostrarError(context, e.mensaje);
      return;
    }
    if (!mounted) return;
    setState(() => _enviado = true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ColoresMarca.crema,
      scrollable: true,
      title: Text(_enviado ? 'Solicitud recibida' : 'Recuperar contraseña'),
      content: _enviado
          // El mismo mensaje exista o no la cuenta, para no revelarlo.
          ? Text(
              'Si ese correo está registrado, recibirás los pasos para crear '
              'una contraseña nueva.\n\n'
              '${Nube.instancia == null ? _notaDemostracion : _notaEnviado}',
            )
          : Form(
              key: _formulario,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Escribe tu correo y te enviaremos los pasos para crear '
                    'una contraseña nueva.',
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('campo_recuperar'),
                    controller: _correo,
                    keyboardType: TextInputType.emailAddress,
                    onFieldSubmitted: (_) => _enviar(),
                    validator: validarCorreo,
                    decoration: decoracionCampo(
                      context,
                      siempreClaro: true,
                      'Correo',
                      icono: Icons.mail_outline_rounded,
                    ),
                  ),
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_enviado ? 'Entendido' : 'Cancelar'),
        ),
        if (!_enviado)
          FilledButton(
            onPressed: _enviando ? null : _enviar,
            child: Text(_enviando ? 'Enviando…' : 'Enviar'),
          ),
      ],
    );
  }
}
