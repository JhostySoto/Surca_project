import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'screens/catalogo_screen.dart';
import 'screens/demanda_screen.dart';
import 'screens/login_screen.dart';
import 'screens/mi_catalogo_screen.dart';
import 'screens/pedidos_screen.dart';
import 'screens/placeholder_screen.dart';
import 'screens/welcome_screen.dart';
import 'tema/tema_app.dart';
import 'theme/app_theme.dart';
import 'theme/control_tema.dart';
import 'theme/ruta_gota.dart';
import 'widgets/marco_telefono.dart';
import 'widgets/siempre_claro.dart';
import 'widgets/surca_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // El logo se carga antes de mostrar la primera pantalla.
  await SurcaLogo.precargar();
  runApp(const SurcaApp());
}

class SurcaApp extends StatefulWidget {
  const SurcaApp({super.key});

  @override
  State<SurcaApp> createState() => _SurcaAppState();
}

class _SurcaAppState extends State<SurcaApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    SurcaColors.oscuro = ControlTema.instancia.esOscuro;
    ControlTema.instancia.addListener(_aplicarModo);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    ControlTema.instancia.removeListener(_aplicarModo);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// El teléfono cambió entre claro y oscuro.
  @override
  void didChangePlatformBrightness() => _aplicarModo();

  void _aplicarModo() {
    final oscuro = ControlTema.instancia.esOscuro;
    if (oscuro == SurcaColors.oscuro) return;
    setState(() => SurcaColors.oscuro = oscuro);
    // Los colores no vienen del contexto, así que se vuelve a dibujar todo sin
    // perder la pantalla en la que está la persona.
    void redibujar(Element elemento) {
      elemento.markNeedsBuild();
      if (elemento is RenderObjectElement) {
        elemento.renderObject.markNeedsPaint();
      }
      elemento.visitChildren(redibujar);
    }

    (context as Element).visitChildren(redibujar);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Surca',
      debugShowCheckedModeBanner: false,
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: ControlTema.instancia.value,
      initialRoute: WelcomeScreen.ruta,
      // En el navegador se ve dentro de un marco de teléfono.
      builder: kIsWeb ? (context, child) => MarcoTelefono(child: child!) : null,
      // El ingreso se abre como una gota desde el botón tocado.
      onGenerateRoute: (ajustes) => ajustes.name == LoginScreen.ruta
          ? RutaGota<void>(
              settings: ajustes,
              origen: ajustes.arguments as Offset?,
              constructor: (_) => const SiempreClaro(child: LoginScreen()),
            )
          : null,
      routes: {
        WelcomeScreen.ruta: (_) => const SiempreClaro(child: WelcomeScreen()),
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
