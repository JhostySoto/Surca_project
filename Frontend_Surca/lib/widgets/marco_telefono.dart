import 'package:flutter/material.dart';

/// Para desarrollo: en la computadora muestra la app dentro de un marco del
/// tamaño del teléfono de pruebas. Se pide al ejecutar con
/// `--dart-define=SURCA_MARCO=true`; sin eso la web usa toda la ventana.
class MarcoTelefono extends StatelessWidget {
  const MarcoTelefono({super.key, required this.child});

  static const activo = bool.fromEnvironment('SURCA_MARCO');

  /// Medidas lógicas del Android de pruebas.
  static const tamano = Size(360, 804);

  /// Las pantallas pensadas para computadora (el panel de administración) lo
  /// activan para usar toda la ventana.
  static final pantallaAncha = ValueNotifier<bool>(false);

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: pantallaAncha,
    builder: (context, ancha, _) => ancha ? child : _enMarco(context),
  );

  Widget _enMarco(BuildContext context) {
    final datos = MediaQuery.of(context);
    if (datos.size.width < 500) return child;
    const barra = EdgeInsets.only(top: 30);
    return ColoredBox(
      color: const Color(0xFF2B2B2B),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: SizedBox.fromSize(
                size: tamano,
                child: MediaQuery(
                  data: datos.copyWith(
                    size: tamano,
                    padding: barra,
                    viewPadding: barra,
                    viewInsets: EdgeInsets.zero,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
