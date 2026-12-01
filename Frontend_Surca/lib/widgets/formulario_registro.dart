import 'package:flutter/material.dart';

import '../tema/tema_app.dart';
import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import 'escalonado.dart';
import 'formulario_cuenta.dart';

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
      mostrarError(
        context,
        'Acepta el aviso de datos personales para continuar.',
      );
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
            SegmentedButton<Rol>(
              style: SegmentedButton.styleFrom(
                backgroundColor: ColoresMarca.crema,
                foregroundColor: ColoresMarca.marron,
                selectedBackgroundColor: ColoresMarca.verdeSuave,
                selectedForegroundColor: ColoresMarca.verdeOscuro,
                side: BorderSide(color: bordeCampoClaro),
                minimumSize: const Size(0, 48),
              ),
              segments: [
                for (final rol in Rol.values)
                  ButtonSegment(
                    value: rol,
                    // Con letra grande se achica en vez de partir la palabra.
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(rol.etiqueta, maxLines: 1, softWrap: false),
                    ),
                    icon: Icon(
                      rol == Rol.productor
                          ? Icons.agriculture_outlined
                          : Icons.shopping_basket_outlined,
                    ),
                  ),
              ],
              showSelectedIcon: false,
              selected: {_rol},
              onSelectionChanged: (s) => setState(() => _rol = s.first),
            ),
          ),
          const SizedBox(height: 12),
          _entra(
            1,
            TextFormField(
              key: const Key('campo_nombre'),
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v?.trim() ?? '').isEmpty ? 'Escribe tu nombre' : null,
              decoration: decoracionCampo(
                context,
                siempreClaro: true,
                'Nombre',
                icono: Icons.person_outline_rounded,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _entra(
            2,
            TextFormField(
              key: const Key('campo_correo'),
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: validarCorreo,
              decoration: decoracionCampo(
                context,
                siempreClaro: true,
                'Correo',
                icono: Icons.mail_outline_rounded,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _entra(
            3,
            CampoContrasena(
              key: const Key('campo_contrasena'),
              controlador: _contrasena,
              ayuda: 'Mínimo 8 caracteres',
              validar: (v) => (v ?? '').length < 8
                  ? 'La contraseña necesita al menos 8 caracteres'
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
              title: const Text(
                'Acepto el aviso de datos personales',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),
          _entra(
            5,
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => verAvisoDatos(context),
                child: const Text('Leer el aviso'),
              ),
            ),
          ),
          const SizedBox(height: 6),
          _entra(
            6,
            BotonEnviar(
              texto: 'Registrarme',
              enviando: _enviando,
              alPulsar: _registrar,
            ),
          ),
        ],
      ),
    );
  }
}
