import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../legal/documentos.dart';
import '../models/usuario.dart';
import 'escalonado.dart';
import 'estilo_acceso.dart';
import 'formulario_cuenta.dart';
import 'selector_rol.dart';
import '../l10n/textos.dart';
import '../l10n/traductor.dart';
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
  bool _aceptaTerminos = false;
  bool _aceptaPrivacidad = false;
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
    if (!_aceptaTerminos || !_aceptaPrivacidad) {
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

  /// En la tarjeta de computadora la casilla va pequeña y sin fondo.
  Widget _aceptacion(TipoLegal tipo) {
    final terminos = tipo == TipoLegal.terminos;
    final clave = Key(terminos ? 'acepta_terminos' : 'acepta_privacidad');
    final valor = terminos ? _aceptaTerminos : _aceptaPrivacidad;
    void marcar(bool? nuevo) => setState(() {
      if (terminos) {
        _aceptaTerminos = nuevo ?? false;
      } else {
        _aceptaPrivacidad = nuevo ?? false;
      }
    });
    if (!EstiloAcceso.enTarjeta(context)) {
      return CheckboxListTile(
        key: clave,
        value: valor,
        onChanged: marcar,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
        dense: true,
        visualDensity: VisualDensity.compact,
        minTileHeight: 32,
        minVerticalPadding: 0,
        horizontalTitleGap: 6,
        activeColor: EstiloAcceso.de(context).marron,
        checkColor: EstiloAcceso.de(context).sobreVerde,
        title: TextoAceptacion(tipo, tamano: 13),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              key: clave,
              value: valor,
              onChanged: marcar,
              activeColor: EstiloAcceso.de(context).marron,
              checkColor: EstiloAcceso.de(context).sobreVerde,
              side: BorderSide(
                color: EstiloAcceso.de(context).textoSuave,
                width: 1.4,
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: TextoAceptacion(tipo, tamano: 13, discreto: true)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tarjeta = EstiloAcceso.enTarjeta(context);
    return Form(
      key: _formulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!tarjeta)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'Soy:'.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: EstiloAcceso.de(context).texto,
                ),
              ),
            ),
          _entra(
            0,
            SelectorRol(
              siempreClaro: Theme.of(context).brightness == Brightness.light,
              valor: _rol,
              alCambiar: (rol) => setState(() => _rol = rol),
            ),
          ),
          const SizedBox(height: 8),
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
                  pista: context.textos.accesoTuNombre,
                  icono: Icons.person_outline_rounded,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 8),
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
          _entra(4, _aceptacion(TipoLegal.terminos)),
          _entra(5, _aceptacion(TipoLegal.privacidad)),
          const SizedBox(height: 6),
          _entra(
            6,
            BotonEnviar(
              texto: context.textos.accesoRegistrarme,
              enviando: _enviando,
              alPulsar: _registrar,
              pildora: !tarjeta,
              amarillo: true,
            ),
          ),
        ],
      ),
    );
  }
}
