import 'package:flutter/material.dart';

import '../../data/api_simulada.dart';
import '../../data/reparto_en_nube.dart';
import '../formulario_cuenta.dart';
import '../../l10n/traductor.dart';

/// Vehículo del repartidor. Todavía no hay dónde guardarlo en la base de datos,
/// así que dura mientras la app esté abierta. Nadie lo verifica todavía.
typedef Vehiculo = ({String tipo, String cilindraje, String placa});

class AlmacenVehiculo {
  AlmacenVehiculo._();

  static final cambios = ValueNotifier<Map<String, Vehiculo>>({});

  static Vehiculo de(String cuenta) =>
      cambios.value[cuenta] ?? (tipo: '', cilindraje: '', placa: '');

  static void guardar(String cuenta, Vehiculo vehiculo) =>
      cambios.value = {...cambios.value, cuenta: vehiculo};
}

/// Formulario para anotar el vehículo.
class EditarVehiculo extends StatefulWidget {
  const EditarVehiculo._(this.cuenta);

  final String cuenta;

  static Future<void> abrir(BuildContext context, String cuenta) =>
      showDialog(context: context, builder: (_) => EditarVehiculo._(cuenta));

  @override
  State<EditarVehiculo> createState() => _EditarVehiculoState();
}

class _EditarVehiculoState extends State<EditarVehiculo> {
  late final _actual = AlmacenVehiculo.de(widget.cuenta);
  late final _tipo = TextEditingController(text: _actual.tipo);
  late final _cilindraje = TextEditingController(text: _actual.cilindraje);
  late final _placa = TextEditingController(text: _actual.placa);

  @override
  void dispose() {
    _tipo.dispose();
    _cilindraje.dispose();
    _placa.dispose();
    super.dispose();
  }

  bool _guardando = false;

  Future<void> _guardar() async {
    if (_guardando) return;
    _guardando = true;
    try {
      await guardarFicha(
        widget.cuenta,
        vehiculo: (
          tipo: _tipo.text.trim(),
          cilindraje: _cilindraje.text.trim(),
          placa: _placa.text.trim().toUpperCase(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) mostrarError(context, e.mensaje);
    } finally {
      _guardando = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget campo(TextEditingController c, String etiqueta, int largo) =>
        TextField(
          controller: c,
          maxLength: largo,
          decoration: InputDecoration(labelText: etiqueta, counterText: ''),
        );
    return AlertDialog(
      title: Text('Datos del vehículo'.tr),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            campo(_tipo, 'Tipo (moto, bicicleta, camioneta)'.tr, 20),
            const SizedBox(height: 10),
            campo(_cilindraje, 'Cilindraje'.tr, 8),
            const SizedBox(height: 10),
            campo(_placa, 'Placa'.tr, 10),
          ],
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
