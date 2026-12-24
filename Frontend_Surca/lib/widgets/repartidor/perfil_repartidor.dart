import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/api_simulada.dart';
import '../../data/control_repartidor.dart';
import '../../data/reparto_en_nube.dart';
import '../formulario_cuenta.dart';
import '../../data/fotos.dart';
import '../../l10n/traductor.dart';
import '../aviso_flotante.dart';

/// Lo que el repartidor cambió de su perfil. Todavía no hay dónde guardarlo en
/// la base de datos, así que dura mientras la app esté abierta.
typedef DatosRepartidor = ({
  String nombre,
  String celular,
  String sector,
  Uint8List? foto,
});

class AlmacenRepartidor {
  AlmacenRepartidor._();

  /// Cambios de cada repartidor, según el nombre con el que entró.
  static final cambios = ValueNotifier<Map<String, DatosRepartidor>>({});

  /// Se puede cambiar en las pruebas.
  static ElegirFoto elegirFoto = elegirFotoDelTelefono;

  static DatosRepartidor de(String cuenta) =>
      cambios.value[cuenta] ??
      (nombre: cuenta, celular: '', sector: '', foto: null);

  static void guardar(String cuenta, DatosRepartidor datos) =>
      cambios.value = {...cambios.value, cuenta: datos};

  static void reiniciar() {
    cambios.value = {};
    elegirFoto = elegirFotoDelTelefono;
  }
}

/// Foto del repartidor, o la inicial de su nombre si no ha subido ninguna.
class AvatarRepartidor extends StatelessWidget {
  const AvatarRepartidor({
    super.key,
    required this.nombre,
    required this.foto,
    required this.radio,
  });

  final String nombre;
  final Uint8List? foto;
  final double radio;

  /// Hasta dos letras, como en el perfil del administrador.
  static String _iniciales(String nombre) {
    final partes = nombre.split(' ').where((p) => p.length > 2).toList();
    if (partes.isEmpty) return nombre.substring(0, 1).toUpperCase();
    return partes.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final foto = this.foto;
    return CircleAvatar(
      radius: radio,
      backgroundColor: colores.primaryContainer,
      backgroundImage: foto == null ? null : MemoryImage(foto),
      child: foto != null
          ? null
          : Text(
              _iniciales(nombre),
              style: TextStyle(
                fontSize: radio * 0.72,
                fontWeight: FontWeight.w700,
                color: colores.onPrimaryContainer,
              ),
            ),
    );
  }
}

/// Ventana para cambiar la foto y los datos del perfil.
class EditarPerfilRepartidor extends StatefulWidget {
  const EditarPerfilRepartidor({super.key, required this.cuenta});

  final String cuenta;

  static Future<void> abrir(BuildContext context, String cuenta) =>
      showDialog<void>(
        context: context,
        builder: (_) => EditarPerfilRepartidor(cuenta: cuenta),
      );

  @override
  State<EditarPerfilRepartidor> createState() => _EditarPerfilState();
}

class _EditarPerfilState extends State<EditarPerfilRepartidor> {
  final _formulario = GlobalKey<FormState>();
  late final _inicial = AlmacenRepartidor.de(widget.cuenta);
  late final _nombre = TextEditingController(text: _inicial.nombre);
  late final _celular = TextEditingController(text: _inicial.celular);
  late final _sector = TextEditingController(text: _inicial.sector);
  late Uint8List? _foto = _inicial.foto;

  @override
  void dispose() {
    _nombre.dispose();
    _celular.dispose();
    _sector.dispose();
    super.dispose();
  }

  Future<void> _subirFoto() async {
    try {
      final foto = await AlmacenRepartidor.elegirFoto(ImageSource.gallery);
      if (foto != null && mounted) setState(() => _foto = foto);
    } catch (_) {
      if (!mounted) return;
      mostrarAvisoFlotante(
        context,
        'No pudimos abrir la foto. Intenta con otra.'.tr,
        tipo: TipoAviso.info,
      );
    }
  }

  bool _guardando = false;

  Future<void> _guardar() async {
    if (_guardando || !_formulario.currentState!.validate()) return;
    _guardando = true;
    try {
      await guardarFicha(
        widget.cuenta,
        datos: (
          nombre: _nombre.text.trim(),
          celular: _celular.text.trim(),
          sector: _sector.text.trim(),
          foto: _foto,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      // El formulario queda abierto para intentarlo otra vez.
      if (mounted) mostrarError(context, e.mensaje);
    } finally {
      _guardando = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // El celular y el sector son opcionales: solo se revisan si se escriben.
    String? opcional(String? valor, String? Function(String?) controlar) =>
        (valor ?? '').trim().isEmpty ? null : controlar(valor);
    return AlertDialog(
      title: Text('Editar perfil'.tr),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Form(
            key: _formulario,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AvatarRepartidor(
                  nombre: _inicial.nombre,
                  foto: _foto,
                  radio: 40,
                ),
                TextButton.icon(
                  onPressed: _subirFoto,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(
                    _foto == null ? 'Subir foto'.tr : 'Cambiar foto'.tr,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nombre,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: 'Nombre'.tr),
                  validator: controlarNombre,
                ),
                TextFormField(
                  controller: _celular,
                  maxLength: 10,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Celular'.tr),
                  validator: (v) => opcional(v, controlarCelular),
                ),
                TextFormField(
                  controller: _sector,
                  maxLength: 60,
                  decoration: InputDecoration(labelText: 'Sector'.tr),
                  validator: (v) => opcional(v, controlarSector),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancelar'.tr),
        ),
        FilledButton(onPressed: _guardar, child: Text('Guardar'.tr)),
      ],
    );
  }
}
