import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/api_simulada.dart';
import '../data/servicio_cuentas.dart';
import '../models/perfil_productor.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/boton_salir.dart';
import '../widgets/formulario_cuenta.dart';
import 'mi_catalogo_screen.dart';
import 'welcome_screen.dart';
import '../l10n/traductor.dart';

/// Datos del local del productor: nombre, tipo, de dónde vienen sus productos y
/// una breve historia. Los compradores los ven al tocar su perfil en el
/// catálogo.
///
/// La primera vez es obligatorio y al guardar lleva a Mi catálogo. Al editar se
/// cierra devolviendo true si se guardó.
class DatosProductorScreen extends StatefulWidget {
  const DatosProductorScreen({super.key, this.editando = false});

  static const ruta = '/datos-productor';

  final bool editando;

  @override
  State<DatosProductorScreen> createState() => _DatosProductorScreenState();
}

class _DatosProductorScreenState extends State<DatosProductorScreen> {
  final _formulario = GlobalKey<FormState>();
  late final PerfilProductor? _actual =
      ServicioCuentas.instancia.perfilProductor;
  late final _local = TextEditingController(text: _actual?.nombreLocal ?? '');
  late final _origen = TextEditingController(text: _actual?.origen ?? '');
  late final _historia = TextEditingController(text: _actual?.historia ?? '');
  late final _telefono = TextEditingController(text: _actual?.telefono ?? '');
  late String _tipo = _actual?.tipo ?? tiposDeLocal.first;
  bool _guardando = false;

  @override
  void dispose() {
    _local.dispose();
    _origen.dispose();
    _historia.dispose();
    _telefono.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || !_formulario.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _guardando = true);
    try {
      await ServicioCuentas.instancia.guardarPerfilProductor(
        PerfilProductor(
          nombreLocal: _local.text.trim(),
          tipo: _tipo,
          origen: _origen.text.trim(),
          historia: _historia.text.trim(),
          telefono: _telefono.text.trim(),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarError(context, e.mensaje);
      return;
    }
    if (!mounted) return;
    if (widget.editando) {
      Navigator.of(context).pop(true);
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil(
        MiCatalogoScreen.ruta,
        (ruta) => ruta.settings.name == WelcomeScreen.ruta,
      );
    }
  }

  static String? _validarTelefono(String? valor) {
    final texto = (valor ?? '').replaceAll(' ', '');
    // Es opcional; si se escribe, debe parecer un número.
    if (texto.isEmpty || RegExp(r'^\+?\d{7,13}$').hasMatch(texto)) return null;
    return 'Revisa el teléfono'.tr;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return PopScope(
      // La primera vez no se puede dejar a medias: se llena o se sale de la
      // cuenta.
      canPop: widget.editando,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.editando,
          title: Text(widget.editando ? 'Mi local'.tr : 'Tu local'.tr),
          actions: [if (!widget.editando) const BotonSalir()],
        ),
        body: AnchoMaximo(
          child: SafeArea(
            child: Form(
              key: _formulario,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.editando
                          ? 'Los compradores ven estos datos en tu perfil.'.tr
                          : 'Cuéntanos de tu local'.tr,
                      style: tema.headlineSmall!.copyWith(
                        fontFamily: 'NotoSerif',
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    if (!widget.editando) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Los compradores verán estos datos cuando toquen tu '
                                'perfil en el catálogo, junto a lo que vendes.'
                            .tr,
                        style: tema.bodyLarge!.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const Key('local_nombre'),
                      controller: _local,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(28)],
                      validator: (v) => (v?.trim() ?? '').length < 3
                          ? 'Escribe el nombre de tu local'.tr
                          : null,
                      decoration: decoracionCampo(
                        context,
                        'Nombre de tu local'.tr,
                        icono: Icons.storefront_outlined,
                        ayuda: 'Es el nombre que verán en el catálogo'.tr,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Tipo de local'.tr, style: tema.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final tipo in tiposDeLocal)
                          ChoiceChip(
                            label: Text(tipo.tr),
                            selected: tipo == _tipo,
                            onSelected: (_) => setState(() => _tipo = tipo),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('local_origen'),
                      controller: _origen,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [LengthLimitingTextInputFormatter(30)],
                      validator: (v) => (v?.trim() ?? '').isEmpty
                          ? 'Escribe de dónde vienen tus productos'.tr
                          : null,
                      decoration: decoracionCampo(
                        context,
                        '¿De dónde vienen tus productos?'.tr,
                        icono: Icons.location_on_outlined,
                        ayuda: 'Parroquia o sector, por ejemplo San Lucas'.tr,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('local_historia'),
                      controller: _historia,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 5,
                      inputFormatters: [LengthLimitingTextInputFormatter(240)],
                      decoration: decoracionCampo(
                        context,
                        'Cuéntales tu historia (opcional)'.tr,
                        ayuda: 'Qué cultivas o produces y cómo lo haces'.tr,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('local_telefono'),
                      controller: _telefono,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                        LengthLimitingTextInputFormatter(16),
                      ],
                      validator: _validarTelefono,
                      decoration: decoracionCampo(
                        context,
                        'Teléfono de contacto (opcional)'.tr,
                        icono: Icons.phone_outlined,
                        ayuda: 'Los compradores lo verán en tu perfil'.tr,
                      ),
                    ),
                    const SizedBox(height: 24),
                    BotonEnviar(
                      texto: widget.editando
                          ? 'Guardar cambios'.tr
                          : 'Guardar y seguir'.tr,
                      enviando: _guardando,
                      alPulsar: _guardar,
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
