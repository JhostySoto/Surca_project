import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Las pruebas usan el teléfono en español; sin esto quedaría en inglés.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    final telefono =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    telefono.localeTestValue = const Locale('es', 'EC');
    telefono.localesTestValue = const [Locale('es', 'EC')];
  });
  // Formatos de fecha de cada idioma. En la app los cargan los delegados de
  // MaterialApp; así también funcionan las pantallas probadas por separado.
  await initializeDateFormatting();
  await testMain();
}
