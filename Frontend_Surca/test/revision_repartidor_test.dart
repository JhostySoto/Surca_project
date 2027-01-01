import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:surca/data/api_admin.dart';
import 'package:surca/data/fotos.dart';
import 'package:surca/widgets/repartidor/foto_documento.dart';
import 'package:surca/widgets/admin/vistas_admin.dart';
import 'package:surca/data/nube/nube.dart';
import 'package:surca/data/nube/nube_memoria.dart';
import 'package:surca/data/servicio_cuentas.dart';
import 'package:surca/models/usuario.dart';
import 'package:surca/screens/admin_screen.dart';
import 'package:surca/screens/repartidor_screen.dart';
import 'package:surca/widgets/admin/datos_admin.dart';
import 'package:surca/widgets/bienvenida_entrada.dart';
import 'package:surca/widgets/repartidor/perfil_repartidor.dart';
import 'package:surca/widgets/repartidor/revision_repartidor.dart';
import 'package:surca/widgets/repartidor/vehiculo_repartidor.dart';

/// Nube en memoria con un repartidor por revisar. Datos inventados.
class _NubeRevision extends NubeMemoria implements NubeConRevision {
  String estado = 'pendiente';
  final subidas = <String>[];

  @override
  Future<RevisionRepartidor?> leerRevision() async =>
      (estado: estado, motivo: '', documentos: subidas);

  @override
  Future<void> subirDocumento(String documento, Uint8List foto) async =>
      subidas.add(documento);

  @override
  String? get uid => 'u-prueba';

  @override
  Future<FichaRepartidor> leerRepartidor() async => (
    telefono: '',
    sector: '',
    vehiculo: 'Bicicleta',
    cilindraje: '',
    placa: '',
  );

  @override
  Future<bool> leerDisponible() async => false;

  @override
  Future<void> cambiarDisponible(bool disponible) async {}

  @override
  Future<void> guardarRepartidor(
    FichaRepartidor ficha, {
    bool? licencia,
    List<String>? turnos,
    String? cedula,
  }) async {}
}

void main() {
  const nombre = 'Repartidor Prueba';

  tearDown(() {
    Nube.instancia = null;
    ServicioCuentas.instancia.usuarioActual = null;
    AlmacenRepartidor.reiniciar();
    AlmacenVehiculo.cambios.value = {};
  });

  testWidgets('sin aprobación no se ve el panel y al aprobarlo sí', (
    tester,
  ) async {
    final nube = _NubeRevision();
    Nube.instancia = nube;
    ServicioCuentas.instancia.usuarioActual = const Usuario(
      nombre: nombre,
      correo: 'reparto@example.com',
      rol: Rol.repartidor,
    );
    await tester.pumpWidget(
      const MaterialApp(home: RepartidorScreen(nombre: nombre)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RevisionPendiente), findsOneWidget);
    expect(find.text('Estamos revisando tus datos'), findsOneWidget);

    nube.estado = 'aprobado';
    await tester.ensureVisible(find.byKey(const Key('revision_actualizar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('revision_actualizar')));
    await tester.pumpAndSettle();
    expect(find.byType(RevisionPendiente), findsNothing);
  });

  testWidgets('la foto se amplía al tocarla y se cambia con otro botón', (
    tester,
  ) async {
    // Imagen inventada de un solo punto.
    final foto = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FotoDocumento(titulo: 'Foto', foto: foto, alElegir: (_) {}),
        ),
      ),
    );
    expect(find.text('Cambiar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ampliar_foto')));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byKey(const Key('cerrar_foto')));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  test('el administrador aprueba a quien estaba por revisar', () async {
    final api = ApiAdminSimulada(demora: Duration.zero);
    expect((await DatosAdmin.pedir(api)).porRevisar, 1);
    await api.revisarRepartidor('u4', true, '');
    final datos = await DatosAdmin.pedir(api);
    expect(datos.porRevisar, 0);
    expect(datos.acciones.first['accion'], 'aprobar_repartidor');
  });

  for (final (donde, medida) in const [
    ('computadora', Size(1280, 1600)),
    ('teléfono', Size(390, 2400)),
  ]) {
    testWidgets('la ficha de revisión abre y aprueba en $donde', (
      tester,
    ) async {
      tester.view
        ..physicalSize = medida
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = ApiAdminSimulada(demora: Duration.zero);
      await tester.pumpWidget(MaterialApp(home: AdminScreen(api: api)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usuarios').first);
      await tester.pumpAndSettle();
      final boton = find.byKey(const Key('revisar_u4'));
      await tester.ensureVisible(boton);
      await tester.pumpAndSettle();
      await tester.tap(boton);
      for (var n = 0; n < 8; n++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Sin foto'), findsNWidgets(3));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('aprobar_repartidor')));
      await tester.pumpAndSettle();
      // La espera de la API simulada necesita que corra el reloj de verdad.
      final datos = await tester.runAsync(() => DatosAdmin.pedir(api));
      expect(datos!.porRevisar, 0);
      // El aviso se retira solo.
      await tester.pump(const Duration(seconds: 6));
    });
  }

  test('solo se aceptan fotos JPG, JPEG o WebP', () async {
    final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, ...List.filled(9, 0)]);
    final webp = Uint8List.fromList('RIFF0000WEBP'.codeUnits);
    final png = Uint8List.fromList([137, 80, 78, 71, ...List.filled(8, 0)]);
    expect(formatoDeFoto(jpg), FormatoFoto.jpg);
    expect(formatoDeFoto(webp), FormatoFoto.webp);
    await expectLater(prepararFoto(png), throwsA(isA<FotoNoAdmitida>()));
  });

  test('el registro sale en CSV sin fórmulas', () {
    final csv = tablaRegistro([
      {
        'accion': 'ocultar_producto',
        'objetivo': '=Mango; "maduro"',
        'admin': 'Administrador de Prueba',
        'motivo': 'Simulado',
        'creado_en': '2026-12-29T17:18:00',
      },
    ]);
    final lineas = csv.split('\r\n');
    expect(lineas, hasLength(2));
    expect(lineas[1], startsWith('"29/12/2026";"17:18";"Productos"'));
    expect(lineas[1], contains('"\'=Mango; ""maduro"""'));
  });

  testWidgets('el saludo se quita solo', (tester) async {
    BienvenidaEntrada.activa = true;
    addTearDown(() => BienvenidaEntrada.activa = false);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              final capa = Overlay.of(context);
              // El consumidor no la ve.
              BienvenidaEntrada.mostrar(capa, rol: Rol.comprador);
              BienvenidaEntrada.mostrar(capa, rol: Rol.admin);
            },
            child: const Text('entrar'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('entrar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('bienvenida_entrada')), findsOneWidget);
    expect(find.text('¡Bienvenido, Administrador!'), findsOneWidget);
    await tester.pump(BienvenidaEntrada.duracion);
    await tester.pumpAndSettle();
    expect(find.text('¡Bienvenido, Administrador!'), findsNothing);
  });
}
