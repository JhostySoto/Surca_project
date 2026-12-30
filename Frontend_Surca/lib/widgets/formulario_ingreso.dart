import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import 'boton_google.dart';
import 'escalonado.dart';
import 'formulario_cuenta.dart';
import 'recuperar_contrasena.dart';
import 'estilo_acceso.dart';
import '../l10n/textos.dart';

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
    final tarjeta = EstiloAcceso.enTarjeta(context);
    final entrar = BotonEnviar(
      texto: context.textos.accesoEntrar,
      enviando: _enviando,
      alPulsar: _entrar,
      pildora: !tarjeta,
      amarillo: true,
    );
    return Form(
      key: _formulario,
      child: Column(
        children: [
          _entra(
            0,
            conEtiqueta(
              context,
              context.textos.accesoCorreoElectronico,
              TextFormField(
                key: const Key('campo_correo'),
                controller: _correo,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (v) => validarCorreo(context, v),
                decoration: decoracionCampo(
                  context,
                  siempreClaro: true,
                  context.textos.accesoCorreo,
                  pista: context.textos.accesoCorreoEjemplo,
                  icono: Icons.mail_outline_rounded,
                ),
              ),
            ),
          ),
          SizedBox(height: tarjeta ? 12 : 10),
          _entra(
            1,
            CampoContrasena(
              key: const Key('campo_contrasena'),
              controlador: _contrasena,
              validar: (v) => (v ?? '').isEmpty
                  ? context.textos.accesoEscribeContrasena
                  : null,
            ),
          ),
          _entra(
            2,
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: tarjeta
                      ? EstiloAcceso.de(context).textoSuave
                      : EstiloAcceso.de(context).verde,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () =>
                    recuperarContrasena(context, correo: _correo.text.trim()),
                child: Text(
                  context.textos.accesoOlvidasteContrasena,
                  style: TextStyle(
                    fontSize: tarjeta ? 13 : 15,
                    fontWeight: tarjeta ? FontWeight.w500 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          // Las ramitas alrededor del botón son solo del teléfono.
          _entra(3, entrar),
          _entra(4, const BotonGoogle()),
        ],
      ),
    );
  }
}
