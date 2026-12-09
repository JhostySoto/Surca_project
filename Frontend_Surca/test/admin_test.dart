import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_admin.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/admin_screen.dart';
import 'package:surca/screens/welcome_screen.dart';
import 'package:surca/widgets/selector_rol.dart';

// Todos los datos son los simulados del panel.
Future<ApiAdminSimulada> _abrir(
  WidgetTester tester, {
  Size tamano = const Size(360, 804),
}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = ApiAdminSimulada(demora: Duration.zero);
  await tester.pumpWidget(MaterialApp(home: AdminScreen(api: api)));
  await tester.pumpAndSettle();
  return api;
}

Future<void> _ir(WidgetTester tester, String seccion) async {
  await tester.tap(find.text(seccion).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('el resumen avisa que los datos son simulados', (tester) async {
    await _abrir(tester);
    expect(find.text('Datos simulados de ejemplo'), findsOneWidget);
    expect(find.text('Productores'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('arriba no hay botones y se sale desde Perfil', (tester) async {
    tester.view.physicalSize = const Size(360, 804);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/panel',
        routes: {
          '/panel': (_) =>
              AdminScreen(api: ApiAdminSimulada(demora: Duration.zero)),
          WelcomeScreen.ruta: (_) => const Scaffold(body: Text('bienvenida')),
        },
        onGenerateInitialRoutes: (_) => [
          MaterialPageRoute(
            builder: (_) =>
                AdminScreen(api: ApiAdminSimulada(demora: Duration.zero)),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Actualizar'), findsNothing);
    expect(find.byTooltip('Cerrar sesión'), findsNothing);
    expect(find.byType(BackButton), findsNothing);

    await _ir(tester, 'Perfil');
    expect(find.text('Administrador de Surca'), findsOneWidget);
    expect(find.text('Datos simulados de ejemplo'), findsNothing);
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('bienvenida'), findsOneWidget);
  });

  testWidgets('en pantalla ancha las secciones van a un lado', (tester) async {
    await _abrir(tester, tamano: const Size(1200, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desactivar pide el motivo y queda en el registro', (
    tester,
  ) async {
    await _abrir(tester);
    await _ir(tester, 'Usuarios');
    await tester.enterText(find.byKey(const Key('buscar_admin')), 'persona2');
    await tester.pumpAndSettle();
    expect(find.text('Persona simulada 1'), findsNothing);

    await tester.tap(find.text('Desactivar'));
    await tester.pumpAndSettle();
    // Sin motivo no se puede confirmar.
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('campo_motivo')), 'Prueba');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Reactivar'), findsOneWidget);

    await _ir(tester, 'Registro');
    expect(find.text('Cuenta desactivada: Persona simulada 2'), findsOneWidget);
    expect(find.text('Motivo: Prueba'), findsOneWidget);
  });

  testWidgets('ocultar un producto lo marca y se puede mostrar otra vez', (
    tester,
  ) async {
    final api = await _abrir(tester);
    await _ir(tester, 'Productos');
    await tester.tap(find.text('Ocultar').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo_motivo')), 'Prueba');
    await tester.pump();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Oculto por administración'), findsOneWidget);

    await tester.tap(find.text('Mostrar'));
    await tester.pumpAndSettle();
    expect(find.text('Oculto por administración'), findsNothing);
    expect(await tester.runAsync(api.acciones), hasLength(2));
  });

  test('sin la API el panel usa los datos simulados', () {
    expect(ApiAdmin.segunLaApp().simulada, isTrue);
  });

  testWidgets('al registrarse no se puede elegir administrador', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SelectorRol(
            valor: Rol.comprador,
            alCambiar: (_) {},
            detalle: true,
          ),
        ),
      ),
    );
    expect(find.text('Productor'), findsOneWidget);
    expect(find.text('Comprador'), findsOneWidget);
    expect(find.text('Administrador'), findsNothing);
  });
}
