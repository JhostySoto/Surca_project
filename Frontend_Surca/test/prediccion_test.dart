import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_simulada.dart';
import 'package:surca/models/demanda.dart';
import 'package:surca/screens/demanda_screen.dart';
import 'package:surca/screens/mi_catalogo_screen.dart';

import 'estados_test.dart' show enApp;

DemandaEstimada _demanda(List<int> antes, List<int> despues) {
  SemanaEstimada s(int c) =>
      SemanaEstimada(inicio: DateTime(2026, 11, 30), cantidad: c.toDouble());
  return DemandaEstimada(
    producto: 'Prueba',
    imagen: '',
    unidad: 'libra',
    generadoEn: DateTime(2026, 11, 26),
    anteriores: antes.map(s).toList(),
    semanas: despues.map(s).toList(),
  );
}

void main() {
  test('marca la semana alta, normal o baja frente al promedio', () {
    final d = _demanda([20, 20, 20, 20], [23, 22, 17]);
    expect(d.nivel(d.semanas[0]), NivelDemanda.alta);
    expect(d.nivel(d.semanas[1]), NivelDemanda.normal);
    expect(d.nivel(d.semanas[2]), NivelDemanda.baja);
    expect(d.total, 62);
  });

  testWidgets('avisa cuánto falta cuando solo alcanza la primera semana', (
    tester,
  ) async {
    await tester.pumpWidget(enApp(DemandaScreen(api: ApiSimulada())));
    await tester.pumpAndSettle();
    expect(find.text('89'), findsOneWidget);
    expect(
      find.text(
        'Te alcanza para la primera semana. Te faltan 39 para '
        'completar las dos.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('muestra lo que más se consume, marcado como simulado', (
    tester,
  ) async {
    await tester.pumpWidget(enApp(DemandaScreen(api: ApiSimulada())));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ver_consumo')));
    await tester.pumpAndSettle();
    expect(find.text('Lo que más se consume en Loja'), findsOneWidget);
    expect(find.textContaining('datos simulados'), findsOneWidget);
    expect(find.textContaining('1. '), findsOneWidget);
  });

  testWidgets('avisa cuando el producto sí alcanza', (tester) async {
    await tester.pumpWidget(enApp(DemandaScreen(api: ApiSimulada())));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mango').last);
    await tester.pumpAndSettle();
    expect(find.text('Te alcanza para las dos semanas.'), findsOneWidget);
  });

  testWidgets('el productor llega a la predicción desde su catálogo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MiCatalogoScreen(api: ApiSimulada()),
        routes: {DemandaScreen.ruta: (_) => const DemandaScreen()},
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Predicción de demanda'));
    await tester.pumpAndSettle();
    expect(find.byType(DemandaScreen), findsOneWidget);
  });

  testWidgets('sin conexión las estadísticas no ofrecen la predicción', (
    tester,
  ) async {
    final api = ApiSimulada()..modo = ModoSimulado.error;
    await tester.pumpWidget(MaterialApp(home: MiCatalogoScreen(api: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.text('Predicción de demanda'), findsNothing);

    // Al volver la conexión y reintentar, la tarjeta regresa.
    api.modo = ModoSimulado.datos;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Predicción de demanda'), findsOneWidget);
  });
}
