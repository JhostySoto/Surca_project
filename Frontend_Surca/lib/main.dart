import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'data/google/proveedor_google_firebase.dart';
import 'data/servicio_cuentas.dart';
import 'l10n/textos.dart';
import 'models/usuario.dart';
import 'screens/admin_screen.dart';
import 'screens/catalogo_screen.dart';
import 'screens/datos_productor_screen.dart';
import 'screens/demanda_screen.dart';
import 'screens/verificar_correo_screen.dart';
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
import 'widgets/ruta_privada.dart';
import 'widgets/siempre_claro.dart';
import 'widgets/surca_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // El logo se carga antes de mostrar la primera pantalla.
  await SurcaLogo.precargar();
  // Firebase y Google, si el teléfono tiene google-services.json. No se espera:
  // el botón de Google aparece cuando esté listo y la bienvenida no se retrasa.
  // Al terminar se recupera la sesión que quedó guardada.
  unawaited(ServicioCuentas.instancia.preparar(prepararGoogle()));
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
      // Español primero: es el que se usa si el teléfono está en otro idioma.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: ControlTema.instancia.value,
      // El cambio entre claro y oscuro es de una sola vez. Con la mezcla
      // animada unas partes cambiaban antes que otras y se notaba un salto.
      themeAnimationStyle: AnimationStyle.noAnimation,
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
        CatalogoScreen.ruta: (_) => const RutaPrivada(child: CatalogoScreen()),
        PedidosScreen.ruta: (context) =>
            RutaPrivada(child: PedidosScreen.desdeRuta(context)),
        DemandaScreen.ruta: (context) => RutaPrivada(
          rol: Rol.productor,
          child: DemandaScreen.desdeRuta(context),
        ),
        MiCatalogoScreen.ruta: (_) =>
            const RutaPrivada(rol: Rol.productor, child: MiCatalogoScreen()),
        DatosProductorScreen.ruta: (_) => const RutaPrivada(
          rol: Rol.productor,
          child: DatosProductorScreen(),
        ),
        AdminScreen.ruta: (_) =>
            const RutaPrivada(rol: Rol.admin, child: AdminScreen()),
        VerificarCorreoScreen.ruta: (_) => const VerificarCorreoScreen(),
        PlaceholderScreen.ruta: (context) => PlaceholderScreen(
          titulo:
              ModalRoute.of(context)?.settings.arguments as String? ?? 'Surca',
        ),
      },
    );
  }
}
