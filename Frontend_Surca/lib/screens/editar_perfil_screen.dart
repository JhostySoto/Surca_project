import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import '../theme/app_theme.dart';
import '../widgets/confirmar_salida.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/formulario_cuenta.dart';

/// Cambia los datos de la cuenta. Se cierra devolviendo true si se guardaron.
class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({super.key, required this.usuario});

  final Usuario usuario;

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.usuario.nombre);
  late final _telefono = TextEditingController(text: widget.usuario.telefono);
  late final _sector = TextEditingController(text: widget.usuario.sector);
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _sector.dispose();
    super.dispose();
  }

  /// Algún campo es distinto de lo que ya está guardado.
  bool _hayCambios() =>
      _nombre.text.trim() != widget.usuario.nombre ||
      _telefono.text.trim() != widget.usuario.telefono ||
      _sector.text.trim() != widget.usuario.sector;

  Future<void> _guardar() async {
    if (_guardando || !_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _guardando = true);
    try {
      await ServicioCuentas.instancia.actualizarPerfil(
        nombre: _nombre.text,
        telefono: _telefono.text,
        sector: _sector.text,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarError(context, e.mensaje);
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  static String? _validarTelefono(String? valor) {
    final texto = (valor ?? '').replaceAll(' ', '');
    // Es opcional; si se escribe, debe parecer un número.
    if (texto.isEmpty || RegExp(r'^\+?\d{7,13}$').hasMatch(texto)) return null;
    return 'Revisa tu teléfono';
  }

  @override
  Widget build(BuildContext context) {
    return ConfirmarSalida(
      escuchar: [_nombre, _telefono, _sector],
      hayCambios: _hayCambios,
      ocupado: _guardando,
      child: Scaffold(
        appBar: AppBar(title: const Text('Editar perfil')),
        body: AnchoMaximo(
          child: SafeArea(
            child: Form(
              key: _formulario,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  children: [
                    TextFormField(
                      key: const Key('perfil_nombre'),
                      controller: _nombre,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      validator: (v) => (v?.trim() ?? '').isEmpty
                          ? 'Escribe tu nombre'
                          : null,
                      decoration: decoracionCampo(
                        'Nombre completo',
                        icono: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('perfil_telefono'),
                      controller: _telefono,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                        LengthLimitingTextInputFormatter(16),
                      ],
                      validator: _validarTelefono,
                      decoration: decoracionCampo(
                        'Teléfono (opcional)',
                        icono: Icons.phone_outlined,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('perfil_sector'),
                      controller: _sector,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      decoration: decoracionCampo(
                        'Sector o barrio (opcional)',
                        icono: Icons.location_on_outlined,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: widget.usuario.correo,
                      enabled: false,
                      decoration: decoracionCampo(
                        'Correo',
                        icono: Icons.mail_outline_rounded,
                        ayuda: 'El correo no se puede cambiar',
                      ),
                    ),
                    const SizedBox(height: 24),
                    BotonEnviar(
                      texto: 'Guardar cambios',
                      enviando: _guardando,
                      alPulsar: _guardar,
                    ),
                    TextButton(
                      onPressed: () => verAvisoDatos(context),
                      child: Text(
                        'Cómo usamos tus datos',
                        style: TextStyle(color: SurcaColors.marron),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
