import 'package:flutter/material.dart';

import '../l10n/traductor.dart';

/// Lista desplegable reutilizable para muchas opciones: al tocarla abre una
/// ventana con buscador. Funciona dentro de un Form.
class SelectorLista extends StatelessWidget {
  const SelectorLista({
    super.key,
    required this.titulo,
    required this.pista,
    required this.opciones,
    required this.valor,
    required this.alElegir,
    this.decoracion,
    this.validar,
  });

  /// Encabezado de la ventana.
  final String titulo;

  /// Lo que se lee cuando todavía no hay nada elegido.
  final String pista;
  final List<String> opciones;
  final String? valor;
  final ValueChanged<String> alElegir;

  /// Para igualar los demás campos del formulario.
  final InputDecoration? decoracion;
  final String? Function(String?)? validar;

  @override
  Widget build(BuildContext context) => FormField<String>(
    // Si cambia el valor desde fuera, el campo se rehace.
    key: ValueKey((titulo, valor, opciones.isEmpty)),
    initialValue: valor,
    validator: validar,
    builder: (campo) {
      final base = decoracion ?? const InputDecoration();
      final vacio = campo.value == null;
      // Con etiqueta, el campo vacío muestra solo el nombre dentro. Si todavía
      // no hay opciones, el nombre sube y se lee qué hace falta.
      final flota = base.labelText != null;
      final soloNombre = flota && vacio && opciones.isNotEmpty;
      return Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: opciones.isEmpty
              ? null
              : () async {
                  final elegido = await showDialog<String>(
                    context: context,
                    builder: (_) =>
                        _Ventana(titulo: titulo, opciones: opciones),
                  );
                  if (elegido == null) return;
                  campo.didChange(elegido);
                  alElegir(elegido);
                },
          child: InputDecorator(
            isEmpty: soloNombre,
            decoration: base.copyWith(
              hintText: null,
              errorText: campo.errorText,
              suffixIcon: const Icon(Icons.expand_more_rounded),
            ),
            child: Text(
              soloNombre ? '' : campo.value ?? pista,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5,
                color: vacio
                    ? Theme.of(context).colorScheme.onSurfaceVariant
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Ventana extends StatefulWidget {
  const _Ventana({required this.titulo, required this.opciones});

  final String titulo;
  final List<String> opciones;

  @override
  State<_Ventana> createState() => _VentanaState();
}

class _VentanaState extends State<_Ventana> {
  String _busqueda = '';

  /// Para que "canar" encuentre "Cañar".
  static String _plano(String s) {
    const con = 'áéíóúüñ';
    const sin = 'aeiouun';
    return s.toLowerCase().split('').map((c) {
      final i = con.indexOf(c);
      return i < 0 ? c : sin[i];
    }).join();
  }

  @override
  Widget build(BuildContext context) {
    final vistas = [
      for (final o in widget.opciones)
        if (_plano(o).contains(_plano(_busqueda.trim()))) o,
    ];
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.titulo,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TextField(
                key: const Key('selector_buscar'),
                onChanged: (v) => setState(() => _busqueda = v),
                decoration: InputDecoration(
                  hintText: 'Buscar'.tr,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: vistas.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'No hay resultados'.tr,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: vistas.length,
                        itemBuilder: (context, i) => ListTile(
                          title: Text(vistas[i]),
                          onTap: () => Navigator.of(context).pop(vistas[i]),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
