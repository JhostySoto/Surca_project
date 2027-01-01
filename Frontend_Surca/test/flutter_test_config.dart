import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:surca/widgets/bienvenida_entrada.dart';
import 'package:surca/widgets/repartidor/ilustracion_repartidor.dart';
import 'package:surca/widgets/amplio/campo_animado.dart';
import 'package:surca/widgets/amplio/paisaje_acceso.dart';
import 'package:surca/widgets/repartidor/mapa_real.dart';

/// Las pruebas usan el teléfono en español; sin esto quedaría en inglés.
///
/// El campo del ingreso queda quieto: un movimiento sin fin no dejaría terminar
/// a `pumpAndSettle`.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  CampoAnimado.animar = false;
  PaisajeAcceso.animar = false;
  IlustracionRepartidor.animar = false;
  BienvenidaEntrada.activa = false;
  // Las pruebas no descargan el mapa de internet.
  MapaReal.conInternet = false;
  setUp(() {
    final telefono =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    telefono.localeTestValue = const Locale('es', 'EC');
    telefono.localesTestValue = const [Locale('es', 'EC')];
  });
  await testMain();
}
