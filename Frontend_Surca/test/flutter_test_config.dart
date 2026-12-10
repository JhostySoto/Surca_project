import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

/// Las pruebas usan el teléfono en español; sin esto quedaría en inglés.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    final telefono =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    telefono.localeTestValue = const Locale('es', 'EC');
    telefono.localesTestValue = const [Locale('es', 'EC')];
  });
  await testMain();
}
