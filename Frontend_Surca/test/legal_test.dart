import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/l10n/app_localizations.dart';
import 'package:surca/l10n/traductor.dart';
import 'package:surca/legal/control_cookies.dart';
import 'package:surca/legal/documentos.dart';
import 'package:surca/main.dart';
import 'package:surca/screens/documento_legal_screen.dart';

import 'ayudas.dart';

Future<void> _abrirDocumento(
  WidgetTester tester,
  TipoLegal tipo, {
  Locale idioma = const Locale('es'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: idioma,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DocumentoLegalScreen(tipo),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    ControlCookies.soloWeb = false;
    ControlCookies.instancia.reiniciar();
    ControlIdioma.instancia.value = const Locale('es');
  });

  group('documentos legales', () {
    testWidgets(
      'la política de privacidad dice cuánto tiempo guarda los datos',
      (tester) async {
        await _abrirDocumento(tester, TipoLegal.privacidad);
        expect(find.text('Política de privacidad'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('5. Cuánto tiempo guardamos tus datos'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.scrollUntilVisible(
          find.text('Pedidos'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.textContaining('1 año desde la fecha del pedido'),
          findsOneWidget,
        );
      },
    );

    testWidgets('los tres documentos existen en los dos idiomas', (_) async {
      for (final tipo in TipoLegal.values) {
        for (final ingles in [false, true]) {
          final doc = TextosLegales.de(tipo, ingles: ingles);
          expect(doc.titulo, isNotEmpty);
          expect(doc.secciones, isNotEmpty);
        }
        expect(
          TextosLegales.de(tipo, ingles: true).secciones.length,
          TextosLegales.de(tipo, ingles: false).secciones.length,
          reason: 'mismas secciones en español e inglés',
        );
      }
    });

    testWidgets('en inglés el documento sale en inglés', (tester) async {
      await _abrirDocumento(
        tester,
        TipoLegal.terminos,
        idioma: const Locale('en'),
      );
      expect(find.text('Terms and Conditions'), findsOneWidget);
      expect(find.text('1. What Surca is'), findsOneWidget);
    });
  });

  group('casilla de aceptación', () {
    testWidgets('los nombres de los documentos son enlaces', (tester) async {
      await abrirIngreso(tester);
      await tester.tap(find.text('Crear cuenta').first);
      await tester.pumpAndSettle();
      expect(find.byType(Checkbox), findsNWidgets(2));
      expect(
        find.textContaining(
          'Acepto la Política de privacidad',
          findRichText: true,
        ),
        findsOneWidget,
      );
      final texto = find.textContaining(
        'Acepto los Términos y condiciones',
        findRichText: true,
      );
      expect(texto, findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('acepta_terminos')));
      await tester.pumpAndSettle();
      // Tocar el nombre abre el documento, sin marcar la casilla.
      final rico = tester.widget<RichText>(texto);
      GestureRecognizer? enlace;
      rico.text.visitChildren((parte) {
        if (parte is TextSpan && parte.text == 'Términos y condiciones') {
          enlace = parte.recognizer;
        }
        return true;
      });
      (enlace! as TapGestureRecognizer).onTap!();
      await tester.pumpAndSettle();
      expect(find.byType(DocumentoLegalScreen), findsOneWidget);
      expect(find.text('2. Aceptación'), findsOneWidget);

      // Al volver, la casilla sigue sin marcar.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      for (final casilla in tester.widgetList<Checkbox>(
        find.byType(Checkbox),
      )) {
        expect(casilla.value, isFalse);
      }
    });
  });

  group('aviso de cookies', () {
    Future<void> entrarSinCuenta(WidgetTester tester) async {
      await pasarEntrada(tester);
      await tester.ensureVisible(find.text('Explorar productos'));
      await tester.tap(find.text('Explorar productos'));
      await tester.pumpAndSettle();
    }

    testWidgets('no sale en el teléfono', (tester) async {
      await tester.pumpWidget(const SurcaApp());
      await pasarEntrada(tester);
      expect(find.byKey(const Key('banner_cookies')), findsNothing);
    });

    testWidgets('en la web no sale en la bienvenida', (tester) async {
      ControlCookies.soloWeb = true;
      await tester.pumpWidget(const SurcaApp());
      await pasarEntrada(tester);
      expect(find.byKey(const Key('banner_cookies')), findsNothing);
    });

    testWidgets('sale al mirar sin cuenta y se va al elegir', (tester) async {
      ControlCookies.soloWeb = true;
      await tester.pumpWidget(const SurcaApp());
      await entrarSinCuenta(tester);
      expect(find.byKey(const Key('banner_cookies')), findsOneWidget);
      expect(
        find.text('Usamos almacenamiento en tu navegador'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('cookies_necesarias')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('banner_cookies')), findsNothing);
      expect(ControlCookies.instancia.preferencias, isFalse);
    });

    testWidgets('se pueden aceptar solo las preferencias', (tester) async {
      ControlCookies.soloWeb = true;
      await tester.pumpWidget(const SurcaApp());
      await entrarSinCuenta(tester);
      await tester.tap(find.byKey(const Key('cookies_personalizar')));
      await tester.pumpAndSettle();
      // En la esquina hay menos alto: el interruptor puede quedar más abajo.
      await tester.ensureVisible(find.byKey(const Key('cookies_preferencias')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cookies_preferencias')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cookies_guardar')));
      await tester.pumpAndSettle();
      expect(ControlCookies.instancia.preferencias, isTrue);
      expect(find.byKey(const Key('banner_cookies')), findsNothing);
    });

    testWidgets('"Más información" abre la política de cookies', (
      tester,
    ) async {
      ControlCookies.soloWeb = true;
      await tester.pumpWidget(const SurcaApp());
      await entrarSinCuenta(tester);
      await tester.tap(find.text('Más información'));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentoLegalScreen), findsOneWidget);
      expect(find.text('Política de cookies'), findsOneWidget);
    });

    testWidgets('cerrar con la X no acepta las preferencias', (tester) async {
      ControlCookies.soloWeb = true;
      await tester.pumpWidget(const SurcaApp());
      await entrarSinCuenta(tester);
      await tester.tap(find.byKey(const Key('cookies_cerrar')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('banner_cookies')), findsNothing);
      expect(ControlCookies.instancia.preferencias, isFalse);
    });

    testWidgets('cerrar al reabrir conserva la elección', (tester) async {
      ControlCookies.soloWeb = true;
      await tester.pumpWidget(const SurcaApp());
      await entrarSinCuenta(tester);
      await tester.tap(find.byKey(const Key('cookies_aceptar')));
      await tester.pumpAndSettle();
      ControlCookies.instancia.reabrir();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cookies_cerrar')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('banner_cookies')), findsNothing);
      expect(ControlCookies.instancia.preferencias, isTrue);
    });

    testWidgets('se puede volver a abrir para cambiar la elección', (
      tester,
    ) async {
      ControlCookies.soloWeb = true;
      await tester.pumpWidget(const SurcaApp());
      await entrarSinCuenta(tester);
      await tester.tap(find.byKey(const Key('cookies_aceptar')));
      await tester.pumpAndSettle();
      expect(ControlCookies.instancia.preferencias, isTrue);
      expect(find.byKey(const Key('banner_cookies')), findsNothing);

      ControlCookies.instancia.reabrir();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('banner_cookies')), findsOneWidget);
    });
  });
}
