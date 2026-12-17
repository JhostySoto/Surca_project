import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/almacen_pagos.dart';
import '../l10n/traductor.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/aviso_flotante.dart';
import '../widgets/boton_grande.dart';

/// El productor anota la cuenta donde recibe las transferencias. La ven solo
/// los compradores que eligen pagar por transferencia uno de sus pedidos.
class DatosBancariosScreen extends StatefulWidget {
  const DatosBancariosScreen({super.key, required this.nombreLocal});

  /// Local al que queda ligada la cuenta.
  final String nombreLocal;

  @override
  State<DatosBancariosScreen> createState() => _DatosBancariosScreenState();
}

class _DatosBancariosScreenState extends State<DatosBancariosScreen> {
  final _formulario = GlobalKey<FormState>();
  late final TextEditingController _titular;
  late final TextEditingController _banco;
  late final TextEditingController _numero;
  late TipoCuenta _tipo;

  @override
  void initState() {
    super.initState();
    final actual = AlmacenPagos.instancia.cuentaDe(widget.nombreLocal);
    // Las cuentas de muestra no se copian: el productor escribe la suya.
    final propia = actual != null && !actual.esSimulado ? actual : null;
    _titular = TextEditingController(text: propia?.titular ?? '');
    _banco = TextEditingController(text: propia?.banco ?? '');
    _numero = TextEditingController(text: propia?.numero ?? '');
    _tipo = propia?.tipo ?? TipoCuenta.ahorros;
  }

  @override
  void dispose() {
    _titular.dispose();
    _banco.dispose();
    _numero.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formulario.currentState!.validate()) {
      mostrarAvisoFlotante(
        context,
        'Revisa los campos marcados.'.tr,
        tipo: TipoAviso.error,
      );
      return;
    }
    AlmacenPagos.instancia.guardarCuenta(
      widget.nombreLocal,
      DatosBancarios(
        titular: _titular.text.trim(),
        banco: _banco.text.trim(),
        tipo: _tipo,
        numero: _numero.text.trim(),
      ),
    );
    mostrarAvisoFlotante(context, 'Datos bancarios guardados'.tr);
    Navigator.of(context).pop(true);
  }

  String? _obligatorio(String? valor) =>
      (valor ?? '').trim().length < 3 ? 'Escribe al menos 3 letras.'.tr : null;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Datos para transferencias'.tr)),
      body: Centrado(
        ancho: 560,
        child: SafeArea(
          child: Form(
            key: _formulario,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Text(
                  'Los compradores que elijan pagar por transferencia verán '
                          'estos datos para enviarte el dinero desde su banco.'
                      .tr,
                  style: tema.bodyLarge!.copyWith(
                    fontSize: 16,
                    color: colores.secondary,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const Key('titular_cuenta'),
                  controller: _titular,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Nombre del titular'.tr,
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: _obligatorio,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('banco_cuenta'),
                  controller: _banco,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Banco o cooperativa'.tr,
                    prefixIcon: const Icon(Icons.account_balance_outlined),
                  ),
                  validator: _obligatorio,
                ),
                const SizedBox(height: 18),
                Text(
                  'Tipo de cuenta'.tr,
                  style: tema.titleMedium!.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<TipoCuenta>(
                  segments: [
                    for (final tipo in TipoCuenta.values)
                      ButtonSegment(value: tipo, label: Text(tipo.etiqueta)),
                  ],
                  selected: {_tipo},
                  onSelectionChanged: (s) => setState(() => _tipo = s.first),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  key: const Key('numero_cuenta'),
                  controller: _numero,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(20),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Número de cuenta'.tr,
                    prefixIcon: const Icon(Icons.pin_outlined),
                  ),
                  validator: (v) => (v ?? '').trim().length < 6
                      ? 'El número debe tener al menos 6 dígitos.'.tr
                      : null,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 18,
                      color: colores.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Por ahora se guardan solo en este teléfono '
                                '(simulado). Nunca te pediremos tu clave del '
                                'banco.'
                            .tr,
                        style: tema.bodySmall!.copyWith(
                          fontSize: 13,
                          color: colores.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                BotonGrande(
                  texto: 'Guardar'.tr,
                  icono: Icons.check_rounded,
                  onPressed: _guardar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
