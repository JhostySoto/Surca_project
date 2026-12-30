import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'widgets/aviso_flotante.dart';

import 'data/google/proveedor_google_firebase.dart';
import 'data/nube/nube_api.dart';
import 'data/registro_salida.dart';
import 'data/servicio_cuentas.dart';
import 'l10n/textos.dart';
import 'l10n/traductor.dart';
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
import 'screens/registro_repartidor_screen.dart';
import 'screens/repartidor_screen.dart';
import 'screens/welcome_screen.dart';
import 'tema/tema_app.dart';
import 'theme/app_theme.dart';
import 'theme/control_tema.dart';
import 'theme/ruta_gota.dart';
import 'widgets/fundido_tema.dart';
import 'widgets/marco_telefono.dart';
import 'widgets/ruta_privada.dart';
import 'widgets/siempre_claro.dart';
import 'widgets/surca_logo.dart';
import 'data/preferencias.dart';
import 'legal/control_cookies.dart';
import 'legal/observador_vista_publica.dart';
import 'legal/documentos.dart';
import 'data/cache_catalogo.dart';
import 'screens/documento_legal_screen.dart';
import 'widgets/legal/banner_cookies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lo que la persona eligió sobre las cookies en su visita anterior (web).
  ControlCookies.instancia.iniciar();
  // En el teléfono, el modo oscuro y el idioma que la persona eligió antes.
  await Preferencias.iniciar();
  // La copia del catálogo para cuando no hay internet.
  CacheCatalogo.iniciar();
  // El logo se carga antes de mostrar la primera pantalla.
  await SurcaLogo.precargar();
  // Firebase y Google, si el teléfono tiene google-services.json. No se espera:
  // el botón de Google aparece cuando esté listo y la bienvenida no se retrasa.
  // Al terminar se recupera la sesión que quedó guardada.
  // En el teléfono, la hora de salida se recuerda aunque se cierre la app.
  if (!kIsWeb) ServicioCuentas.instancia.salida = RegistroSalidaArchivo();
  unawaited(ServicioCuentas.instancia.preparar(prepararGoogle()));
  runApp(const SurcaApp());
}

class SurcaApp extends StatefulWidget {
  const SurcaApp({super.key});

  @override
  State<SurcaApp> createState() => _SurcaAppState();
}

class _SurcaAppState extends State<SurcaApp> with WidgetsBindingObserver {
  final _fundido = GlobalKey<FundidoTemaState>();
  final _navegador = GlobalKey<NavigatorState>();
  final _vistaPublica = ObservadorVistaPublica(CatalogoScreen.rutaPublica);
  final _avisos = GlobalKey<ScaffoldMessengerState>();

  /// La app quedó oculta y todavía no se ha vuelto.
  bool _fuera = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        // Al volver se repiten estos estados: vale la primera hora anotada.
        if (_fuera) return;
        _fuera = true;
        unawaited(ServicioCuentas.instancia.anotarSalida());
      case AppLifecycleState.resumed || AppLifecycleState.inactive:
        if (!_fuera) return;
        _fuera = false;
        unawaited(_alVolver());
      case AppLifecycleState.detached:
        return;
    }
  }

  Future<void> _alVolver() async {
    if (await ServicioCuentas.instancia.volver()) _pedirIngreso();
  }

  /// El servidor rechazó la sesión mientras la app estaba abierta.
  void _vencida() {
    if (ServicioCuentas.instancia.usuarioActual == null) return;
    ServicioCuentas.instancia.cerrarSesion(anular: false);
    _pedirIngreso();
  }

  void _pedirIngreso() {
    _navegador.currentState?.pushNamedAndRemoveUntil(
      WelcomeScreen.ruta,
      (_) => false,
    );
    final capa = _navegador.currentState?.overlay;
    if (capa != null) {
      mostrarAvisoEn(
        capa,
        'Tu sesión venció. Vuelve a iniciar sesión.'.tr,
        tipo: TipoAviso.info,
        // Se queda más: la bienvenida tarda en armarse detrás.
        duracion: const Duration(seconds: 8),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    SurcaColors.oscuro = ControlTema.instancia.esOscuro;
    ControlTema.instancia.addListener(_aplicarModo);
    ControlIdioma.instancia.delTelefono(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    ControlIdioma.instancia.addListener(_aplicarIdioma);
    WidgetsBinding.instance.addObserver(this);
    NubeApi.alVencer = _vencida;
  }

  @override
  void dispose() {
    ControlTema.instancia.removeListener(_aplicarModo);
    ControlIdioma.instancia.removeListener(_aplicarIdioma);
    WidgetsBinding.instance.removeObserver(this);
    NubeApi.alVencer = null;
    super.dispose();
  }

  /// Se cambió el idioma del teléfono o el de la app.
  @override
  void didChangeLocales(List<Locale>? locales) {
    if (locales != null && locales.isNotEmpty) {
      ControlIdioma.instancia.delTelefono(locales.first);
    }
  }

  /// El teléfono cambió entre claro y oscuro.
  @override
  void didChangePlatformBrightness() => _aplicarModo();

  void _aplicarModo() {
    final oscuro = ControlTema.instancia.esOscuro;
    if (oscuro == SurcaColors.oscuro) return;
    // La foto de la pantalla se toma antes de que cambie nada.
    _fundido.currentState?.capturar();
    setState(() => SurcaColors.oscuro = oscuro);
    _redibujar();
  }

  /// Se tocó el botón de idioma.
  void _aplicarIdioma() {
    setState(() {});
    _redibujar();
  }

  /// Los colores y los textos no vienen del contexto, así que se vuelve a
  /// dibujar todo sin perder la pantalla en la que está la persona.
  void _redibujar() {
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
      // Sin la barra de desplazamiento que aparece al mover la página; se sigue
      // bajando igual con la rueda, el panel táctil, el teclado o el dedo.
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        scrollbars: false,
      ),
      navigatorKey: _navegador,
      navigatorObservers: [_vistaPublica],
      scaffoldMessengerKey: _avisos,
      // El del teléfono, o el que la persona eligió con su botón.
      locale: ControlIdioma.instancia.value,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: temaClaro,
      darkTheme: temaOscuro,
      themeMode: ControlTema.instancia.value,
      // Sin la mezcla de Flutter: unas partes cambiaban antes que otras y se
      // notaba un salto. La suavidad la pone FundidoTema.
      themeAnimationStyle: AnimationStyle.noAnimation,
      initialRoute: WelcomeScreen.ruta,
      builder: (context, child) => Stack(
        children: [
          Positioned.fill(
            child: FundidoTema(
              key: _fundido,
              // Solo si se pide, el navegador muestra un marco de teléfono.
              child: kIsWeb && MarcoTelefono.activo
                  ? MarcoTelefono(child: child!)
                  : child!,
            ),
          ),
          // Aviso de cookies, por encima de las pantallas.
          ListenableBuilder(
            listenable: ControlCookies.instancia,
            builder: (context, _) => ControlCookies.instancia.mostrar
                ? Positioned.fill(
                    child: BannerCookies(
                      alVerPolitica: () async => _navegador.currentState?.push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const DocumentoLegalScreen(TipoLegal.cookies),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      // El ingreso, el catálogo y el registro de repartidor se abren como una
      // gota desde el centro.
      onGenerateRoute: (ajustes) {
        final pantalla = switch (ajustes.name) {
          LoginScreen.ruta => const LoginScreen(),
          LoginScreen.rutaRegistro => const LoginScreen(registro: true),
          // Se puede mirar sin cuenta; pedir sigue pidiendo iniciar sesión.
          CatalogoScreen.rutaPublica => const CatalogoScreen(publico: true),
          RegistroRepartidorScreen.ruta => const SiempreClaro(
            child: RegistroRepartidorScreen(),
          ),
          _ => null,
        };
        return pantalla == null
            ? null
            : RutaGota<void>(settings: ajustes, constructor: (_) => pantalla);
      },
      // Una dirección que no existe lleva a la bienvenida.
      onUnknownRoute: (ajustes) => MaterialPageRoute<void>(
        settings: const RouteSettings(name: WelcomeScreen.ruta),
        builder: (_) => const WelcomeScreen(),
      ),
      routes: {
        WelcomeScreen.ruta: (_) => const WelcomeScreen(),
        CatalogoScreen.ruta: (_) => const RutaPrivada(child: CatalogoScreen()),
        PedidosScreen.ruta: (context) =>
            RutaPrivada(child: PedidosScreen.desdeRuta(context)),
        DemandaScreen.ruta: (_) =>
            const RutaPrivada(rol: Rol.productor, child: DemandaScreen()),
        MiCatalogoScreen.ruta: (_) =>
            const RutaPrivada(rol: Rol.productor, child: MiCatalogoScreen()),
        DatosProductorScreen.ruta: (_) => const RutaPrivada(
          rol: Rol.productor,
          child: DatosProductorScreen(),
        ),
        AdminScreen.ruta: (_) =>
            const RutaPrivada(rol: Rol.admin, child: AdminScreen()),
        // Solo tiene sentido con una sesión esperando activarse.
        VerificarCorreoScreen.ruta: (_) =>
            ServicioCuentas.instancia.usuarioActual == null
            ? const WelcomeScreen()
            : const VerificarCorreoScreen(),
        // Solo para cuentas de repartidor. Quien recién completa el registro
        // simulado entra directo, sin pasar por esta ruta.
        RepartidorScreen.ruta: (_) => RutaPrivada(
          rol: Rol.repartidor,
          child: RepartidorScreen(
            nombre: ServicioCuentas.instancia.usuarioActual?.nombre,
          ),
        ),
        PlaceholderScreen.ruta: (context) => PlaceholderScreen(
          titulo:
              ModalRoute.of(context)?.settings.arguments as String? ?? 'Surca',
        ),
      },
    );
  }
}
