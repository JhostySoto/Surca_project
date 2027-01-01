import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/control_repartidor.dart';
import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import '../widgets/amplio/perfil_amplio.dart';
import '../widgets/catalogo/riel_catalogo.dart';
import '../widgets/confirmar_salida.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/ancho_maximo.dart';
import '../l10n/traductor.dart';

/// Cambia los datos de la cuenta. Se cierra devolviendo true si se guardaron.
class EditarPerfilScreen extends StatefulWidget {
  const EditarPerfilScreen({super.key, required this.usuario, this.barra});

  final Usuario usuario;

  /// Solo en computadora: la barra de arriba. Recibe cómo salir de aquí.
  final Widget Function(void Function(VoidCallback destino) salir)? barra;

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
    return 'Revisa tu teléfono'.tr;
  }

  /// Solo en computadora: sale de esta pantalla y va a [destino]. Con cambios
  /// sin guardar primero pregunta y se queda en el catálogo.
  void _salir(VoidCallback destino) {
    if (_guardando || _hayCambios()) {
      Navigator.of(context).maybePop();
      return;
    }
    Navigator.of(context).pop();
    destino();
  }

  @override
  Widget build(BuildContext context) {
    final barra = widget.barra;
    final amplia = barra != null && RielCatalogo.deComputadora(context);
    return ConfirmarSalida(
      escuchar: [_nombre, _telefono, _sector],
      hayCambios: _hayCambios,
      ocupado: _guardando,
      child: Scaffold(
        appBar: amplia ? null : AppBar(title: Text('Editar perfil'.tr)),
        body: amplia
            ? PerfilAmplio(
                barra: barra(_salir),
                formulario: _formulario,
                usuario: widget.usuario,
                nombre: _nombre,
                telefono: _telefono,
                sector: _sector,
                campoNombre: _campoNombre(context),
                campoTelefono: _campoTelefono(context),
                campoSector: _campoSector(context),
                campoCorreo: _campoCorreo(context),
                enviando: _guardando,
                alGuardar: _guardar,
              )
            : _angosta(context),
      ),
    );
  }

  Widget _angosta(BuildContext context) => Centrado(
    ancho: 560,
    child: SafeArea(
      child: Form(
        key: _formulario,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              _campoNombre(context),
              const SizedBox(height: 16),
              _campoTelefono(context),
              const SizedBox(height: 16),
              _campoSector(context),
              const SizedBox(height: 16),
              _campoCorreo(context),
              const SizedBox(height: 24),
              BotonEnviar(
                texto: 'Guardar cambios'.tr,
                enviando: _guardando,
                alPulsar: _guardar,
              ),
              TextButton(
                onPressed: () => verAvisoDatos(context),
                child: Text(
                  'Cómo usamos tus datos'.tr,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: Theme.of(context).colorScheme.secondary),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _campoNombre(BuildContext context) => TextFormField(
    key: const Key('perfil_nombre'),
    controller: _nombre,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.next,
    inputFormatters: filtrosNombre(),
    validator: (v) =>
        (v?.trim() ?? '').isEmpty ? 'Escribe tu nombre'.tr : controlarNombre(v),
    decoration: decoracionCampo(
      context,
      'Nombre completo'.tr,
      icono: Icons.person_outline_rounded,
    ),
  );

  Widget _campoTelefono(BuildContext context) => TextFormField(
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
      context,
      'Teléfono (opcional)'.tr,
      icono: Icons.phone_outlined,
    ),
  );

  Widget _campoSector(BuildContext context) => TextFormField(
    key: const Key('perfil_sector'),
    controller: _sector,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [LengthLimitingTextInputFormatter(60)],
    decoration: decoracionCampo(
      context,
      'Sector o barrio (opcional)'.tr,
      icono: Icons.location_on_outlined,
    ),
  );

  Widget _campoCorreo(BuildContext context) => TextFormField(
    initialValue: widget.usuario.correo,
    enabled: false,
    decoration: decoracionCampo(
      context,
      'Correo'.tr,
      icono: Icons.mail_outline_rounded,
      ayuda: 'El correo no se puede cambiar'.tr,
    ),
  );
}
