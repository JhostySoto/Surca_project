import 'package:flutter/material.dart';

import '../data/cantones_ecuador.dart';
import '../l10n/traductor.dart';
import 'selector_lista.dart';

/// Provincia y cantón del Ecuador. El valor es "Cantón, Provincia" y queda
/// vacío mientras no se elija el cantón.
class SelectorCanton extends StatefulWidget {
  const SelectorCanton({
    super.key,
    required this.valor,
    required this.alCambiar,
    this.obligatorio = false,
    this.enFila = false,
    this.decoracion,
  });

  final String valor;
  final ValueChanged<String> alCambiar;
  final bool obligatorio;

  /// Los dos lado a lado, si hay ancho.
  final bool enFila;

  /// Para igualar los demás campos del formulario.
  final InputDecoration Function(String nombre, IconData icono)? decoracion;

  @override
  State<SelectorCanton> createState() => _SelectorCantonState();
}

class _SelectorCantonState extends State<SelectorCanton> {
  late String? _provincia = leerUbicacion(widget.valor)?.provincia;
  late String? _canton = leerUbicacion(widget.valor)?.canton;

  InputDecoration _decoracion(String nombre, IconData icono) =>
      widget.decoracion?.call(nombre, icono) ??
      InputDecoration(
        labelText: nombre,
        prefixIcon: Icon(icono),
        border: const OutlineInputBorder(),
      );

  @override
  Widget build(BuildContext context) {
    final provincia = SelectorLista(
      key: const Key('selector_provincia'),
      titulo: 'Provincia'.tr,
      pista: 'Elige tu provincia'.tr,
      opciones: cantonesPorProvincia.keys.toList(),
      valor: _provincia,
      decoracion: _decoracion('Provincia'.tr, Icons.map_outlined),
      validar: widget.obligatorio
          ? (v) => v == null ? 'Elige tu provincia'.tr : null
          : null,
      alElegir: (v) {
        if (v == _provincia) return;
        setState(() {
          _provincia = v;
          _canton = null;
        });
        widget.alCambiar('');
      },
    );
    final canton = SelectorLista(
      key: const Key('selector_canton'),
      titulo: 'Cantón'.tr,
      pista: _provincia == null
          ? 'Primero la provincia'.tr
          : 'Elige tu cantón'.tr,
      opciones: cantonesPorProvincia[_provincia] ?? const [],
      valor: _canton,
      decoracion: _decoracion('Cantón'.tr, Icons.place_outlined),
      validar: widget.obligatorio
          ? (v) => v == null ? 'Elige tu cantón'.tr : null
          : null,
      alElegir: (v) {
        setState(() => _canton = v);
        widget.alCambiar(unirUbicacion(v, _provincia!));
      },
    );
    return widget.enFila
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: provincia),
              const SizedBox(width: 18),
              Expanded(child: canton),
            ],
          )
        : Column(children: [provincia, const SizedBox(height: 16), canton]);
  }
}
