import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as ruta;
import 'package:sqflite/sqflite.dart';

import '../l10n/traductor.dart';
import '../models/perfil_productor.dart';
import '../models/producto.dart';
import '../models/usuario.dart';

typedef LocalGuardado = ({String uid, PerfilProductor perfil});

/// El último catálogo que se pudo descargar.
typedef CopiaCatalogo = ({
  DateTime fecha,
  List<Producto> productos,
  List<LocalGuardado> locales,
});

/// Copia en el teléfono (SQLite) para poder ver el catálogo sin internet. Solo
/// sirve para mirar: sin conexión no se hacen pedidos ni publicaciones.
///
/// Guarda además quién tenía la sesión abierta, para que la app pueda abrirse
/// sin red; eso se borra al cerrar sesión. Las fotos no se guardan.
///
/// Si la base falla, la app sigue igual que si no hubiera copia.
class CacheCatalogo {
  CacheCatalogo({this._fabrica, this._archivo});

  /// Null donde no hay SQLite (web y computadora) y en las pruebas.
  static CacheCatalogo? instancia;

  /// Se llama al arrancar la app.
  static void iniciar() {
    if (kIsWeb) return;
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      instancia = CacheCatalogo();
    }
  }

  final DatabaseFactory? _fabrica;
  final String? _archivo;
  Future<Database>? _base;

  Future<Database> _abrir() => _base ??= () async {
    final fabrica = _fabrica ?? databaseFactory;
    final archivo =
        _archivo ?? ruta.join(await fabrica.getDatabasesPath(), 'catalogo.db');
    return fabrica.openDatabase(
      archivo,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (bd, _) async {
          await bd.execute(
            'CREATE TABLE productos (posicion INTEGER PRIMARY KEY, datos TEXT NOT NULL)',
          );
          await bd.execute(
            'CREATE TABLE locales (uid TEXT PRIMARY KEY, datos TEXT NOT NULL)',
          );
          // Una sola fila por dato: la fecha de la copia y la sesión.
          await bd.execute(
            'CREATE TABLE datos (clave TEXT PRIMARY KEY, valor TEXT NOT NULL)',
          );
        },
      ),
    );
  }();

  Future<T?> _intentar<T>(Future<T?> Function(Database bd) accion) async {
    try {
      return await accion(await _abrir());
    } catch (error) {
      debugPrint('Copia local: ${error.runtimeType}');
      return null;
    }
  }

  /// Reemplaza la copia anterior por completo.
  Future<void> guardar(
    List<Producto> productos,
    List<LocalGuardado> locales, {
    DateTime? fecha,
  }) => _intentar<bool>((bd) async {
    await bd.transaction((t) async {
      await t.delete('productos');
      await t.delete('locales');
      final lote = t.batch();
      for (var i = 0; i < productos.length; i++) {
        lote.insert('productos', {
          'posicion': i,
          'datos': jsonEncode(productos[i].toJson()),
        });
      }
      for (final local in locales) {
        lote.insert('locales', {
          'uid': local.uid,
          'datos': jsonEncode({
            'nombre_local': local.perfil.nombreLocal,
            'tipo': local.perfil.tipo,
            'origen': local.perfil.origen,
            'historia': local.perfil.historia,
            'telefono': local.perfil.telefono,
            'es_simulado': local.perfil.esSimulado,
          }),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      lote.insert('datos', {
        'clave': 'fecha',
        'valor': (fecha ?? DateTime.now()).toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      lote.insert('datos', {
        'clave': 'ingles',
        'valor': jsonEncode(contenidoTraducido),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await lote.commit(noResult: true);
    });
    return true;
  });

  /// Null si nunca se guardó nada.
  Future<CopiaCatalogo?> leer() => _intentar((bd) async {
    final fecha = await _dato(bd, 'fecha');
    if (fecha == null) return null;
    final ingles = await _dato(bd, 'ingles');
    if (ingles != null) {
      contenidoTraducido.addAll(
        (jsonDecode(ingles) as Map<String, dynamic>).cast<String, String>(),
      );
    }
    Map<String, dynamic> abrir(Map<String, Object?> fila) =>
        jsonDecode(fila['datos']! as String) as Map<String, dynamic>;
    return (
      fecha: DateTime.parse(fecha),
      productos: [
        for (final f in await bd.query('productos', orderBy: 'posicion'))
          Producto.fromJson(abrir(f)),
      ],
      locales: [
        for (final f in await bd.query('locales'))
          (uid: f['uid']! as String, perfil: _perfil(abrir(f))),
      ],
    );
  });

  static PerfilProductor _perfil(Map<String, dynamic> d) => PerfilProductor(
    nombreLocal: d['nombre_local'] as String,
    tipo: d['tipo'] as String,
    origen: d['origen'] as String,
    historia: d['historia'] as String,
    telefono: d['telefono'] as String,
    esSimulado: d['es_simulado'] as bool,
  );

  Future<String?> _dato(Database bd, String clave) async {
    final filas = await bd.query(
      'datos',
      where: 'clave = ?',
      whereArgs: [clave],
    );
    return filas.isEmpty ? null : filas.first['valor']! as String;
  }

  Future<void> guardarSesion(String uid, Usuario usuario) =>
      _intentar<bool>((bd) async {
        await bd.insert('datos', {
          'clave': 'sesion',
          'valor': jsonEncode({
            'uid': uid,
            'nombre': usuario.nombre,
            'correo': usuario.correo,
            'rol': usuario.rol.name,
            'telefono': usuario.telefono,
            'sector': usuario.sector,
          }),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        return true;
      });

  /// La persona guardada, solo si es la de [uid].
  Future<Usuario?> leerSesion(String uid) => _intentar((bd) async {
    final texto = await _dato(bd, 'sesion');
    if (texto == null) return null;
    final d = jsonDecode(texto) as Map<String, dynamic>;
    if (d['uid'] != uid) return null;
    return Usuario(
      nombre: d['nombre'] as String,
      correo: d['correo'] as String,
      rol: Rol.values.byName(d['rol'] as String),
      telefono: d['telefono'] as String,
      sector: d['sector'] as String,
    );
  });

  Future<void> borrarSesion() => _intentar<bool>((bd) async {
    await bd.delete('datos', where: 'clave = ?', whereArgs: ['sesion']);
    return true;
  });

  Future<void> cerrar() async {
    final base = _base;
    _base = null;
    await (await base)?.close();
  }
}
