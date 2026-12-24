import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/transicion_suave.dart';

/// Tema único del grupo. La semilla es el verde de Surca, cuando el cliente
/// confirme su color basta con cambiar [colorCliente].
const colorCliente = Color(0xFF1F4D2E);

/// La letra de toda la app. Sus pesos están declarados en `pubspec.yaml`.
const fuenteCliente = 'Poppins';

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

  // Catálogo del comprador: borde dorado suave y globo del carrito.
  static const dorado = Color(0xFFD9BE7A);
  static const terracota = Color(0xFFA8552F);
  static const amarillo = Color(0xFFF2C14E);
  static const amarilloFuerte = Color(0xFFDFA92B);

  // Ilustraciones de la bienvenida, el ingreso y el productor (Félix).
  static const verdeOscuro = colorCliente;
  static const verdeSuave = Color(0xFF8DB580);
  static const marron = Color(0xFF7A5230);
  static const crema = Color(0xFFF6F0E4);
  static const blanco = Color(0xFFFFFFFF);
  static const negro = Color(0xFF000000);
  static const bordeCampo = Color(0xFF4E6A55);
  static const sombra = Color(0x66000000);
  static const sombraSuave = Color(0x33000000);
  static const sombraLogo = Color(0x40000000);
  static const sombraTitulo = Color(0x99102C1A);
  static const hojasTenues = Color(0x1AF6F0E4);
  static const fondoBotonFoto = Color(0xCC3A3A33);
  static const neblinaClara = Color(0x26FFFFF0);
  static const neblinaVerde = Color(0x1F1F4D2E);
  static const montanaLejana = Color(0xFFA8C3A2);
  static const montanaLejanaBase = Color(0xFF8CAD8C);
  static const montanaCercana = Color(0xFF6F9772);
  static const montanaCercanaBase = Color(0xFF3F6E4C);
  static const sembrio = Color(0xFF3A6B47);
  static const rama = Color(0xFF6F9A6C);
  static const campoTinta = Color(0xFF133820);
  static const campoLuz = Color(0xFF316242);
  static const brumaClara = Color(0x3DCFE0C3);
  static const brumaTransparente = Color(0x00CFE0C3);
  static const veloCampoArriba = Color(0x22487D58);
  static const veloCampoMedio = Color(0x00487D58);
  static const veloCampoAbajo = Color(0x400C2815);
  static const manchaCampoClara = Color(0x14CFE0C3);
  static const manchaCampoOscura = Color(0x2208200F);
  static const filoCampo = Color(0xFF568C62);
  static const plantaHonda = Color(0xFF2C6139);
  static const plantaMedia = Color(0xFF447C48);
  static const plantaClara = Color(0xFF649A5A);
  static const plantaPalida = Color(0xFF8DB478);
  static const plantaPaja = Color(0xFFB6BF86);
  static const venaHoja = Color(0x66CDE0B0);
  static const cultivoClaro = Color(0xFFD3E2C8);
  static const cultivoMedio = Color(0xFF5F8F5C);
  static const tierraOscura = Color(0xFF5E3D22);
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
    fontFamily: fuenteCliente,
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
