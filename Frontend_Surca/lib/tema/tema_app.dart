import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/transicion_suave.dart';

/// Tema único del grupo. La semilla es el verde de Surca, cuando el cliente
/// confirme su color basta con cambiar [colorCliente].
const colorCliente = Color(0xFF1F4D2E);

/// Los dos temas salen de la misma función, solo cambia el brillo.
final temaClaro = _crearTema(Brightness.light);
final temaOscuro = _crearTema(Brightness.dark);

/// Colores de la marca que no cambian con el modo.
class ColoresMarca {
  /// Texto sin elegir sobre el verde de la barra, con contraste de 5.3.
  static const textoBarra = Color(0xFFA8C99C);
  static const brilloBarra = Color(0x1FF6F0E4);
  static const transparente = Color(0x00000000);
  static const tinta = Color(0xFF1B1B18);
}

/// Íconos de la barra de estado, contrarios al fondo.
SystemUiOverlayStyle estiloBarra(Brightness fondo) =>
    (fondo == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: ColoresMarca.transparente);

ThemeData _crearTema(Brightness brillo) {
  final oscuro = brillo == Brightness.dark;
  Color elegir(int claro, int noche) => Color(oscuro ? noche : claro);
  final colores =
      ColorScheme.fromSeed(
        seedColor: colorCliente,
        brightness: brillo,
      ).copyWith(
        primary: elegir(0xFF1F4D2E, 0xFF9FCB8F),
        onPrimary: elegir(0xFFF6F0E4, 0xFF14150F),
        primaryContainer: elegir(0xFFBBD3B3, 0xFF3F5C39),
        onPrimaryContainer: elegir(0xFF1F4D2E, 0xFFEDE8DC),
        secondary: elegir(0xFF7A5230, 0xFFD9B48E),
        onSecondary: elegir(0xFFF6F0E4, 0xFF14150F),
        surface: elegir(0xFFF6F0E4, 0xFF14150F),
        onSurface: elegir(0xFF1B1B18, 0xFFEDE8DC),
        surfaceContainerLow: elegir(0xFFFFFFFF, 0xFF1F211A),
        outline: elegir(0xFF4E6A55, 0xFF7E9A83),
        outlineVariant: elegir(0xFFE0D5C0, 0xFF3B3E32),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colores,
    scaffoldBackgroundColor: colores.surface,
    appBarTheme: AppBarTheme(systemOverlayStyle: estiloBarra(brillo)),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final plataforma in TargetPlatform.values)
          plataforma: const TransicionSuave(),
      },
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 52,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
        color: colores.primary,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        height: 1.4,
        color: colores.secondary,
      ),
      labelLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
    ),
  );
}
