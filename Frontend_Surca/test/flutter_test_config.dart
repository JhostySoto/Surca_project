import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:surca/widgets/amplio/campo_animado.dart';

/// Las pruebas usan el teléfono en español; sin esto quedaría en inglés.
///
/// El campo del ingreso queda quieto: un movimiento sin fin no dejaría terminar
/// a `pumpAndSettle`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  CampoAnimado.animar = false;
  setUp(() {
    final telefono =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    telefono.localeTestValue = const Locale('es', 'EC');
    telefono.localesTestValue = const [Locale('es', 'EC')];
  });
  await testMain();
}
