import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'screens/catalogo_screen.dart';
import 'screens/demanda_screen.dart';
import 'screens/login_screen.dart';
import 'screens/mi_catalogo_screen.dart';
import 'screens/pedidos_screen.dart';
import 'screens/placeholder_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';
import 'theme/ruta_gota.dart';
import 'widgets/marco_telefono.dart';
import 'widgets/surca_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // El logo se carga antes de mostrar la primera pantalla.
  await SurcaLogo.precargar();
  runApp(const SurcaApp());
}

class SurcaApp extends StatelessWidget {
  const SurcaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Surca',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: WelcomeScreen.ruta,
      // En el navegador se ve dentro de un marco de teléfono.
      builder: kIsWeb ? (context, child) => MarcoTelefono(child: child!) : null,
      // El ingreso se abre como una gota desde el botón tocado.
      onGenerateRoute: (ajustes) => ajustes.name == LoginScreen.ruta
          ? RutaGota<void>(
              settings: ajustes,
              origen: ajustes.arguments as Offset?,
              constructor: (_) => const LoginScreen(),
            )
          : null,
      routes: {
        WelcomeScreen.ruta: (_) => const WelcomeScreen(),
        CatalogoScreen.ruta: (_) => const CatalogoScreen(),
        PedidosScreen.ruta: (_) => const PedidosScreen(),
        DemandaScreen.ruta: (_) => const DemandaScreen(),
        MiCatalogoScreen.ruta: (_) => const MiCatalogoScreen(),
        PlaceholderScreen.ruta: (context) => PlaceholderScreen(
          titulo:
              ModalRoute.of(context)?.settings.arguments as String? ?? 'Surca',
        ),
      },
    );
  }
}
