import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/entregas.dart';
import '../l10n/traductor.dart';
import '../models/pedido.dart';
import 'aviso_flotante.dart';
import 'estrellas_productor.dart' show colorEstrella;
import 'formulario_cuenta.dart' show mostrarError;
import 'selector_canton.dart';
import '../data/api_simulada.dart';

/// Provincia, cantón, dirección y celular para la entrega a domicilio.
class CamposEntrega extends StatelessWidget {
  const CamposEntrega({
    super.key,
    required this.canton,
    required this.alElegirCanton,
    required this.direccion,
    required this.telefono,
  });

  final String canton;
  final ValueChanged<String> alElegirCanton;
  final TextEditingController direccion;
  final TextEditingController telefono;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SelectorCanton(valor: canton, alCambiar: alElegirCanton),
      const SizedBox(height: 16),
      TextField(
        key: const Key('entrega_direccion'),
        controller: direccion,
        inputFormatters: [LengthLimitingTextInputFormatter(200)],
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: 'Dirección y referencia'.tr,
          prefixIcon: const Icon(Icons.home_outlined),
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      TextField(
        key: const Key('entrega_telefono'),
        controller: telefono,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        decoration: InputDecoration(
          labelText: 'Celular de contacto'.tr,
          prefixIcon: const Icon(Icons.phone_outlined),
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Solo el repartidor que tome tu pedido verá tu nombre y tu celular.'.tr,
        style: Theme.of(context).textTheme.bodySmall!
            .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}

/// Ventana para poner o corregir la dirección de un pedido ya hecho.
class _DialogoEntrega extends StatefulWidget {
  const _DialogoEntrega(this.inicial);

  final EntregaPedido? inicial;

  @override
  State<_DialogoEntrega> createState() => _DialogoEntregaState();
}

class _DialogoEntregaState extends State<_DialogoEntrega> {
  late String _canton = widget.inicial?.canton ?? '';
  late final _direccion = TextEditingController(
    text: widget.inicial?.direccion,
  );
  late final _telefono = TextEditingController(text: widget.inicial?.telefono);
  String? _falta;

  @override
  void dispose() {
    _direccion.dispose();
    _telefono.dispose();
    super.dispose();
  }

  void _guardar() {
    final DatosEntrega datos = (
      direccion: _direccion.text.trim(),
      canton: _canton,
      telefono: _telefono.text,
      pago: 'al_recibir',
    );
    final falta = faltaEnEntrega(datos);
    if (falta != null) {
      setState(() => _falta = falta.tr);
      return;
    }
    Navigator.of(context).pop(datos);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('¿Dónde te lo entregamos?'.tr),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CamposEntrega(
              canton: _canton,
              alElegirCanton: (v) => setState(() => _canton = v),
              direccion: _direccion,
              telefono: _telefono,
            ),
            if (_falta != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _falta!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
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

/// En "Mis pedidos": dónde llega, quién lo lleva y sus estrellas.
class EntregaDelPedido extends StatelessWidget {
  const EntregaDelPedido({super.key, required this.pedido});

  final Pedido pedido;

  Future<void> _direccion(BuildContext context, EntregaPedido actual) async {
    final datos = await showDialog<DatosEntrega>(
      context: context,
      builder: (_) => _DialogoEntrega(
        actual.direccion.isEmpty ? Entregas.instancia.ultima : actual,
      ),
    );
    if (datos == null || !context.mounted) return;
    await _intentar(
      context,
      () => Entregas.instancia.guardar(pedido.id, datos),
      'Listo'.tr,
    );
  }

  Future<void> _intentar(
    BuildContext context,
    Future<void> Function() accion,
    String bien,
  ) async {
    try {
      await accion();
      if (context.mounted) mostrarAvisoFlotante(context, bien);
    } on ApiException catch (e) {
      if (context.mounted) mostrarError(context, e.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Entregas.instancia,
    builder: (context, _) {
      final entregas = Entregas.instancia;
      final e = entregas.de(pedido.id);
      if (!entregas.activo || e == null) return const SizedBox.shrink();
      final colores = Theme.of(context).colorScheme;
      final letra = Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colores.secondary,
      );
      final entregado = pedido.estado == EstadoPedido.entregado;
      final porLlegar =
          pedido.estado == EstadoPedido.enviado ||
          pedido.estado == EstadoPedido.confirmado;
      final Widget contenido;
      if (e.repartidor.isNotEmpty) {
        contenido = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              (entregado ? 'Te lo entregó {0}' : '{0} lleva tu pedido').trCon([
                e.repartidor,
              ]),
              style: letra,
            ),
            if (entregado)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      key: Key('repartidor_${pedido.id}_$i'),
                      tooltip: i == 1
                          ? '1 estrella'.tr
                          : '{0} estrellas'.trCon([i]),
                      onPressed: () => _intentar(
                        context,
                        () => entregas.calificar(pedido.id, i),
                        '¡Gracias por tu opinión!'.tr,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      icon: Icon(
                        i <= e.estrellas
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 26,
                        color: colorEstrella,
                      ),
                    ),
                ],
              ),
          ],
        );
      } else if (porLlegar) {
        contenido = Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            if (e.direccion.isNotEmpty)
              Text('Envío a: {0}'.trCon([e.direccion]), style: letra),
            TextButton.icon(
              key: Key('direccion_${pedido.id}'),
              onPressed: () => _direccion(context, e),
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(
                e.direccion.isEmpty
                    ? 'Agregar dirección de entrega'.tr
                    : 'Cambiar'.tr,
              ),
            ),
          ],
        );
      } else {
        return const SizedBox.shrink();
      }
      return Padding(padding: const EdgeInsets.only(top: 10), child: contenido);
    },
  );
}
