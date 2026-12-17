import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import 'boton_google.dart';
import 'escalonado.dart';
import 'formulario_cuenta.dart';
import 'selector_rol.dart';
import '../l10n/textos.dart';
import 'legal/texto_aceptacion.dart';

/// Campos para crear una cuenta de productor o comprador, con consentimiento de
/// datos personales.
class FormularioRegistro extends StatefulWidget {
  const FormularioRegistro({super.key, required this.presencia});

  /// Controla cómo aparecen los campos.
  final Animation<double> presencia;

  @override
  State<FormularioRegistro> createState() => _FormularioRegistroState();
}

class _FormularioRegistroState extends State<FormularioRegistro> {
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  Rol _rol = Rol.comprador;
  bool _acepta = false;
  bool _enviando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formulario.currentState!.validate()) return;
    if (!_acepta) {
      mostrarError(context, context.textos.legalAceptaParaContinuar);
      return;
    }
    setState(() => _enviando = true);
    try {
      final usuario = await ServicioCuentas.instancia.registrar(
        nombre: _nombre.text,
        correo: _correo.text,
        contrasena: _contrasena.text,
        rol: _rol,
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
    lado: 1,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _entra(
            0,
            SelectorRol(
              siempreClaro: true,
              valor: _rol,
              alCambiar: (rol) => setState(() => _rol = rol),
            ),
          ),
          const SizedBox(height: 12),
          _entra(
            1,
            conEtiqueta(
              context,
              context.textos.accesoNombre,
              TextFormField(
                key: const Key('campo_nombre'),
                controller: _nombre,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (v) => (v?.trim() ?? '').isEmpty
                    ? context.textos.accesoEscribeNombre
                    : null,
                decoration: decoracionCampo(
                  context,
                  siempreClaro: true,
                  context.textos.accesoNombre,
                  icono: Icons.person_outline_rounded,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _entra(
            2,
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
          const SizedBox(height: 10),
          _entra(
            3,
            CampoContrasena(
              key: const Key('campo_contrasena'),
              controlador: _contrasena,
              ayuda: context.textos.accesoMinimoCaracteres,
              validar: (v) => (v ?? '').length < 8
                  ? context.textos.accesoContrasenaCorta
                  : null,
            ),
          ),
          const SizedBox(height: 4),
          _entra(
            4,
            CheckboxListTile(
              value: _acepta,
              onChanged: (v) => setState(() => _acepta = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
              horizontalTitleGap: 6,
              activeColor: ColoresMarca.verdeOscuro,
              title: const TextoAceptacion(),
            ),
          ),
          const SizedBox(height: 6),
          _entra(
            6,
            BotonEnviar(
              texto: context.textos.accesoRegistrarme,
              enviando: _enviando,
              alPulsar: _registrar,
            ),
          ),
          _entra(7, const BotonGoogle()),
        ],
      ),
    );
  }
}
