import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/almacen_pedidos.dart';
import '../../data/api_simulada.dart';
import '../../models/producto.dart';
import '../../l10n/textos.dart';

/// Abre la hoja para cambiar el nombre, el precio y las existencias de un
/// producto.
/// Devuelve el producto ya guardado, o null si se cerró sin guardar.
Future<Producto?> editarProducto(
  BuildContext context, {
  required Producto producto,
  required ApiSimulada api,
}) {
  return showModalBottomSheet<Producto>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _HojaEditar(producto: producto, api: api),
  );
}

class _HojaEditar extends StatefulWidget {
  const _HojaEditar({required this.producto, required this.api});

  final Producto producto;
  final ApiSimulada api;

  @override
  State<_HojaEditar> createState() => _HojaEditarState();
}

class _HojaEditarState extends State<_HojaEditar> {
  late final _nombre = TextEditingController(text: widget.producto.nombre);
  late final List<Producto> _opciones = widget.producto.opciones;
  late final List<TextEditingController> _precios = [
    for (final o in _opciones)
      TextEditingController(
        text: (o.precioCentavos / 100).toStringAsFixed(2).replaceAll('.', ','),
      ),
  ];
  late final List<TextEditingController> _cantidades = [
    for (final o in _opciones)
      TextEditingController(text: '${widget.api.disponibles(o)}'),
  ];

  bool _guardando = false;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    for (final c in [..._precios, ..._cantidades]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    if (nombre.length < 2) {
      setState(() => _error = context.textos.errorNombreProducto);
      return;
    }
    var nuevo = widget.producto.copyWith(nombre: nombre);
    for (var i = 0; i < _opciones.length; i++) {
      final opcion = _opciones[i];
      final precio = double.tryParse(
        _precios[i].text.trim().replaceAll(',', '.'),
      );
      final quedan = int.tryParse(_cantidades[i].text.trim());
      if (precio == null || precio <= 0 || quedan == null || quedan < 0) {
        setState(() => _error = context.textos.errorPrecioCantidad);
        return;
      }
      final centavos = (precio * 100).round();
      // Lo que se escribe es lo que queda; se suma lo que ya se pidió.
      final total = quedan + AlmacenPedidos.instancia.pedidas(opcion.id);
      if (opcion.id == widget.producto.id) {
        nuevo = nuevo.copyWith(
          precioCentavos: centavos,
          cantidadDisponible: total,
        );
      } else {
        nuevo = nuevo.copyWith(
          otraPresentacion: (
            unidad: opcion.unidad,
            precioCentavos: centavos,
            cantidadDisponible: total,
          ),
        );
      }
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final guardado = await widget.api.actualizarProducto(nuevo);
      if (mounted) Navigator.of(context).pop(guardado);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = e.mensaje;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.textos.editarProductoNombre(widget.producto.nombre),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: colores.primary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('editar_nombre'),
              controller: _nombre,
              enabled: !_guardando,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [LengthLimitingTextInputFormatter(60)],
              decoration: InputDecoration(
                labelText: context.textos.nombreProducto,
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < _opciones.length; i++) ...[
              if (_opciones.length > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    context.textos.porUnidadTitulo(
                      context.textos.unidadDeVenta(_opciones[i].unidad),
                    ),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colores.secondary,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _precios[i],
                      enabled: !_guardando,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: _opciones.length > 1
                            ? context.textos.precio
                            : context.textos.precioPorUnidad(
                                context.textos.unidadDeVenta(
                                  _opciones[i].unidad,
                                ),
                              ),
                        prefixText: '\$ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _cantidades[i],
                      enabled: !_guardando,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.textos.disponibles,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(fontSize: 15, color: colores.error),
              ),
              const SizedBox(height: 10),
            ],
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
              child: _guardando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Text(context.textos.guardarCambios),
            ),
          ],
        ),
      ),
    );
  }
}
