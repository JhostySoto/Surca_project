import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/screens/catalogo_screen.dart';
import 'package:surca/screens/demanda_screen.dart';
import 'package:surca/screens/pedidos_screen.dart';
import 'package:surca/theme/app_theme.dart';

/// Muestra una pantalla sola, con el tema de la app.
Widget enApp(Widget pantalla) =>
    MaterialApp(theme: AppTheme.actual, home: pantalla);

/// Una fila por pantalla: cómo crearla y qué texto aparece en cada estado.
final casos = <String, (Widget Function(ApiSimulada), String, String, String)>{
  'catálogo': (
    (api) => CatalogoScreen(api: api),
    'Cargando el catálogo…',
    'Papa chola',
    'No hay productos todavía',
  ),
  'mis pedidos': (
    (api) => PedidosScreen(api: api),
    'Cargando tus pedidos…',
    'Total \$2,25',
    'Aún no tienes pedidos',
  ),
  'demanda': (
    (api) => DemandaScreen(api: api),
    'Calculando la demanda…',
    'Semana del 30 nov',
    'Todavía no hay estimación',
  ),
};

void main() {
  for (final MapEntry(key: nombre, value: caso) in casos.entries) {
    final (crear, textoCarga, textoDatos, textoVacio) = caso;

    testWidgets('$nombre: muestra la carga y después los datos', (
      tester,
    ) async {
      await tester.pumpWidget(enApp(crear(ApiSimulada())));
      await tester.pump();
      expect(find.text(textoCarga), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text(textoDatos), findsOneWidget);
    });

    testWidgets('$nombre: muestra el estado vacío', (tester) async {
      await tester.pumpWidget(
        enApp(crear(ApiSimulada(modo: ModoSimulado.vacio))),
      );
      await tester.pumpAndSettle();
      expect(find.text(textoVacio), findsOneWidget);
    });

    testWidgets('$nombre: muestra el error y se recupera al reintentar', (
      tester,
    ) async {
      final api = ApiSimulada(modo: ModoSimulado.error);
      await tester.pumpWidget(enApp(crear(api)));
      await tester.pumpAndSettle();
      expect(find.text('Algo salió mal'), findsOneWidget);

      api.modo = ModoSimulado.datos; // vuelve la conexión
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text(textoDatos), findsOneWidget);
    });
  }

  testWidgets('el menú de simulación cambia el estado en pantalla', (
    tester,
  ) async {
    await tester.pumpWidget(enApp(PedidosScreen(api: ApiSimulada())));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Probar estados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Error de conexión'));
    await tester.pumpAndSettle();
    expect(find.text('Algo salió mal'), findsOneWidget);
  });
}
