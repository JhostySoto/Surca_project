import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/models/demanda.dart';
import 'package:surca/widgets/resultado_demanda.dart';

// Cifras inventadas (simuladas), como las que entrega el servidor.
void main() {
  testWidgets('sin ventas anteriores muestra el aviso y no compara', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ResultadoDemanda(
            demanda: DemandaEstimada(
              producto: 'Yuca',
              imagen: '',
              unidad: 'libra',
              generadoEn: DateTime(2026, 12, 30),
              aviso: 'Dato simulado de prueba',
              semanas: [
                SemanaEstimada(inicio: DateTime(2027, 1, 3), cantidad: 79.4),
                SemanaEstimada(inicio: DateTime(2027, 1, 10), cantidad: 80.6),
              ],
            ),
            disponibles: 100,
          ),
        ),
      ),
    );
    expect(find.text('Dato simulado de prueba'), findsOneWidget);
    expect(find.text('160'), findsOneWidget);
    expect(find.text('Semana normal'), findsNothing);
    expect(find.textContaining('15 %'), findsNothing);
  });
}
