import 'package:flutter/material.dart';

import '../data/api_simulada.dart';
import 'brote_cargando.dart';
import '../l10n/textos.dart';

/// Pide datos y muestra el estado que corresponda: carga, error, vacío o con datos.
/// Para volver a pedirlos desde afuera basta con cambiar la [Key].
class CargaDatos<T> extends StatefulWidget {
  const CargaDatos({
    super.key,
    required this.cargar,
    required this.estaVacio,
    required this.conDatos,
    required this.textoCarga,
    required this.tituloVacio,
    required this.textoVacio,
    this.vacio,
  });

  final Future<T> Function() cargar;
  final bool Function(T datos) estaVacio;
  final Widget Function(BuildContext context, T datos) conDatos;
  final String textoCarga;
  final String tituloVacio;
  final String textoVacio;

  /// Dibujo propio para cuando no hay nada. Sin él se usa el aviso común.
  final WidgetBuilder? vacio;

  @override
  State<CargaDatos<T>> createState() => _CargaDatosState<T>();
}

class _CargaDatosState<T> extends State<CargaDatos<T>> {
  // La petición se guarda en el estado para no repetirla en cada redibujado.
  late Future<T> _peticion = widget.cargar();

  void _reintentar() {
    setState(() {
      _peticion = widget.cargar();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _peticion,
      builder: (context, respuesta) {
        if (respuesta.connectionState != ConnectionState.done) {
          return _Aviso(
            icono: const BroteCargando(),
            titulo: widget.textoCarga,
          );
        }
        if (respuesta.hasError) {
          final error = respuesta.error;
          return _Aviso(
            icono: Icon(
              Icons.wifi_off_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.secondary,
            ),
            titulo: context.textos.algoSalioMal,
            texto: error is ApiException
                ? error.mensaje
                : context.textos.problemaInesperado,
            textoBoton: context.textos.reintentar,
            alPulsar: _reintentar,
          );
        }
        final datos = respuesta.data as T;
        if (widget.estaVacio(datos)) {
          final propio = widget.vacio;
          if (propio != null) return propio(context);
          return _Aviso(
            icono: Icon(
              Icons.inbox_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            titulo: widget.tituloVacio,
            texto: widget.textoVacio,
            textoBoton: context.textos.actualizar,
            alPulsar: _reintentar,
          );
        }
        return widget.conDatos(context, datos);
      },
    );
  }
}

/// Mensaje centrado que usan los estados de carga, error y vacío.
class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icono,
    required this.titulo,
    this.texto,
    this.textoBoton,
    this.alPulsar,
  });

  final Widget icono;
  final String titulo;
  final String? texto;
  final String? textoBoton;
  final VoidCallback? alPulsar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            icono,
            const SizedBox(height: 20),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            if (texto != null) ...[
              const SizedBox(height: 8),
              Text(
                texto!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                  fontSize: 17,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
            if (textoBoton != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                onPressed: alPulsar,
                style: FilledButton.styleFrom(minimumSize: const Size(200, 52)),
                child: Text(textoBoton!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
