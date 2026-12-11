import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import 'adornos_bienvenida.dart';
import 'boton_google.dart';
import 'escalonado.dart';
import 'formulario_cuenta.dart';
import 'recuperar_contrasena.dart';
import '../l10n/traductor.dart';

/// Campos para entrar con correo y contraseña.
class FormularioIngreso extends StatefulWidget {
  const FormularioIngreso({super.key, required this.presencia});

  /// Controla cómo aparecen los campos.
  final Animation<double> presencia;

  @override
  State<FormularioIngreso> createState() => _FormularioIngresoState();
}

class _FormularioIngresoState extends State<FormularioIngreso> {
  final _formulario = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _enviando = true);
    try {
      final usuario = await ServicioCuentas.instancia.iniciarSesion(
        _correo.text,
        _contrasena.text,
      );
      if (!mounted) return;
      entrarSegunRol(context, usuario.rol);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      mostrarError(context, e.mensaje);
    }
  }

  Widget _entra(int orden, Widget child) => Escalonado(
    presencia: widget.presencia,
    orden: orden,
    lado: -1,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formulario,
      child: Column(
        children: [
          _entra(
            0,
            TextFormField(
              key: const Key('campo_correo'),
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: validarCorreo,
              decoration: decoracionCampo(
                context,
                siempreClaro: true,
                'Correo'.tr,
                icono: Icons.mail_outline_rounded,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _entra(
            1,
            CampoContrasena(
              key: const Key('campo_contrasena'),
              controlador: _contrasena,
              validar: (v) =>
                  (v ?? '').isEmpty ? 'Escribe tu contraseña'.tr : null,
            ),
          ),
          _entra(
            2,
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: ColoresMarca.marron,
                ),
                onPressed: () =>
                    recuperarContrasena(context, correo: _correo.text.trim()),
                child: Text(
                  '¿Olvidaste tu contraseña?'.tr,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
          ),
          _entra(
            3,
            MarcoDeRamas(
              child: BotonEnviar(
                texto: 'Entrar'.tr,
                icono: Icons.arrow_forward_rounded,
                enviando: _enviando,
                alPulsar: _entrar,
              ),
            ),
          ),
          _entra(4, const BotonGoogle()),
        ],
      ),
    );
  }
}
