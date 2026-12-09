import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/l10n/textos.dart';
import 'package:surca/screens/catalogo_screen.dart';

/// Abre el catálogo con el teléfono en el idioma [codigo].
Future<void> abrirCatalogo(WidgetTester tester, String codigo) async {
  tester.platformDispatcher.localeTestValue = Locale(codigo);
  tester.platformDispatcher.localesTestValue = [Locale(codigo)];
  await tester.pumpWidget(
    const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CatalogoScreen(),
    ),
  );
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  test('el español va primero entre los idiomas', () {
    expect(AppLocalizations.supportedLocales.first, const Locale('es'));
  });

  testWidgets('el catálogo se ve en español', (tester) async {
    await abrirCatalogo(tester, 'es');

    expect(find.text('Fresco de Loja'), findsOneWidget);
    expect(find.text('Todos'), findsOneWidget);
    expect(find.byTooltip('Mi carrito'), findsOneWidget);
  });

  testWidgets('con el teléfono en inglés el catálogo cambia', (tester) async {
    await abrirCatalogo(tester, 'en');

    expect(find.text('Fresh from Loja'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.byTooltip('My cart'), findsOneWidget);
    expect(find.text('Fresco de Loja'), findsNothing);
  });

  testWidgets('con un idioma sin traducir se usa el español', (tester) async {
    await abrirCatalogo(tester, 'fr');

    expect(find.text('Fresco de Loja'), findsOneWidget);
  });

  test('el número de productos usa plural', () {
    final textos = lookupAppLocalizations(const Locale('es'));

    expect(textos.productorConProductos('Finca', 1), 'Finca, 1 producto');
    expect(textos.productorConProductos('Finca', 3), 'Finca, 3 productos');
  });
}
