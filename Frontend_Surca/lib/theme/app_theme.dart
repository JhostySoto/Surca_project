import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'transicion_suave.dart';

/// Colores originales de Surca. No cambian con el modo: se usan en las escenas
/// dibujadas (bienvenida, paisajes y barra de abajo).
class SurcaFijos {
  static const verdeOscuro = Color(0xFF1F4D2E);
  static const verdeSuave = Color(0xFF8DB580);
  static const marron = Color(0xFF7A5230);
  static const crema = Color(0xFFF6F0E4);
  static const blanco = Color(0xFFFFFFFF);
}

/// Colores de Surca: tierra y campo, sin amarillos. Cambian con el modo claro u
/// oscuro. Cada nombre dice su papel en el modo claro: en el oscuro, [crema]
/// sigue siendo el fondo y [verdeOscuro] el color principal.
class SurcaColors {
  /// Lo actualiza la app cuando cambia el modo.
  static bool oscuro = false;

  static Color _elegir(Color claro, Color noche) => oscuro ? noche : claro;

  /// Principal: títulos y botones.
  static Color get verdeOscuro =>
      _elegir(SurcaFijos.verdeOscuro, const Color(0xFF9FCB8F));

  /// Realces y etiquetas.
  static Color get verdeSuave =>
      _elegir(SurcaFijos.verdeSuave, const Color(0xFF3F5C39));

  /// Textos secundarios.
  static Color get marron =>
      _elegir(SurcaFijos.marron, const Color(0xFFD9B48E));

  /// Fondo de las pantallas.
  static Color get crema => _elegir(SurcaFijos.crema, const Color(0xFF14150F));

  /// Tarjetas y campos.
  static Color get blanco =>
      _elegir(SurcaFijos.blanco, const Color(0xFF1F211A));

  static Color get borde =>
      _elegir(const Color(0xFFE0D5C0), const Color(0xFF3B3E32));

  /// Texto casi negro, o casi blanco de noche.
  static Color get tinta =>
      _elegir(const Color(0xFF1B1B18), const Color(0xFFEDE8DC));

  /// Fondo de los recuadros de resumen.
  static Color get arena =>
      _elegir(const Color(0xFFEFE4D2), const Color(0xFF2B2C22));

  /// Íconos de la barra de estado, contrarios al fondo.
  static SystemUiOverlayStyle get barraEstado =>
      (oscuro ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent);
}

class AppTheme {
  /// Tema claro, sin importar el modo elegido.
  static ThemeData get claro {
    final antes = SurcaColors.oscuro;
    SurcaColors.oscuro = false;
    final tema = actual;
    SurcaColors.oscuro = antes;
    return tema;
  }

  /// Tema del modo que esté activo en [SurcaColors.oscuro].
  static ThemeData get actual {
    final scheme = ColorScheme.fromSeed(
      seedColor: SurcaColors.verdeOscuro,
      primary: SurcaColors.verdeOscuro,
      secondary: SurcaColors.marron,
      surface: SurcaColors.crema,
      brightness: SurcaColors.oscuro ? Brightness.dark : Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: SurcaColors.crema,
      appBarTheme: AppBarTheme(systemOverlayStyle: SurcaColors.barraEstado),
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
          color: SurcaColors.verdeOscuro,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          height: 1.4,
          color: SurcaColors.marron,
        ),
        labelLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );
  }
}
