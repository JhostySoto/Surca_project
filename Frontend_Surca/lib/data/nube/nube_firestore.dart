import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/perfil_productor.dart';
import '../../models/producto.dart';
import '../../models/usuario.dart';
import '../api_simulada.dart';
import 'nube.dart';
import '../../l10n/traductor.dart';

/// La nube de verdad: Firebase Authentication y Cloud Firestore.
///
/// Colecciones:
/// - `usuarios/{uid}`: nombre, correo, tipo de cuenta, teléfono y sector.
/// - `productores/{uid}`: el local del productor.
/// - `productos/{id}`: cada producto publicado y el `uid` de su dueño.
///
/// Las reglas de seguridad están en `firestore.rules` y se pegan en la consola
/// de Firebase.
class NubeFirestore implements Nube {
  NubeFirestore();

  static const _espera = Duration(seconds: 12);

  FirebaseFirestore get _bd => FirebaseFirestore.instance;

  static ApiException get _sinConexion => ApiException(
    'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.'.tr,
  );

  /// Traduce los errores de Firebase a un mensaje para la persona.
  Future<T> _proteger<T>(Future<T> Function() accion) async {
    try {
      return await accion().timeout(_espera);
    } on TimeoutException {
      throw _sinConexion;
    } on FirebaseAuthException catch (e) {
      throw switch (e.code) {
        'email-already-in-use' => ApiException(
          'Ese correo ya está registrado. Inicia sesión.'.tr,
        ),
        'weak-password' => ApiException(
          'La contraseña es muy débil. Usa al menos 8 caracteres.'.tr,
        ),
        'invalid-email' => ApiException('Revisa tu correo.'.tr),
        'wrong-password' || 'user-not-found' || 'invalid-credential' =>
          CredencialesInvalidas('Correo o contraseña incorrectos.'.tr),
        'too-many-requests' => ApiException(
          'Demasiados intentos. Espera un momento e inténtalo otra vez.'.tr,
        ),
        'operation-not-allowed' => ApiException(
          'El ingreso con correo todavía no está activado.'.tr,
        ),
        _ => _sinConexion,
      };
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw ApiException('No tienes permiso para hacer eso.'.tr);
      }
      throw _sinConexion;
    }
  }

  @override
  String? get uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  Future<String> registrarCorreo(String correo, String contrasena) =>
      _proteger(() async {
        final r = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: correo,
          password: contrasena,
        );
        return r.user!.uid;
      });

  @override
  Future<String> entrarConCorreo(String correo, String contrasena) =>
      _proteger(() async {
        final r = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: correo,
          password: contrasena,
        );
        return r.user!.uid;
      });

  @override
  Future<void> enviarVerificacion() => _proteger(() async {
    await FirebaseAuth.instance.currentUser?.sendEmailVerification();
  });

  @override
  Future<bool> correoVerificado() => _proteger(() async {
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) return false;
    await usuario.reload();
    final actual = FirebaseAuth.instance.currentUser;
    if (actual == null || !actual.emailVerified) return false;
    // Las reglas leen el permiso de la sesión, así que se renueva.
    await actual.getIdToken(true);
    return true;
  });

  @override
  Future<String?> sesionGuardada() => _proteger(
    () async => (await FirebaseAuth.instance.authStateChanges().first)?.uid,
  );

  @override
  Future<void> enviarRecuperacion(String correo) => _proteger(() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: correo);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found') rethrow;
    }
  });

  @override
  Future<void> salir() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Si falla, la sesión de la app ya se cerró.
    }
  }

  @override
  Future<Usuario?> leerUsuario(String uid) => _proteger(() async {
    final doc = await _bd.collection('usuarios').doc(uid).get();
    final d = doc.data();
    if (d == null) return null;
    return Usuario(
      nombre: d['nombre'] as String? ?? '',
      correo: d['correo'] as String? ?? '',
      rol: Rol.values.byName(d['rol'] as String? ?? 'comprador'),
      telefono: d['telefono'] as String? ?? '',
      sector: d['sector'] as String? ?? '',
    );
  });

  @override
  Future<void> guardarUsuario(String uid, Usuario usuario) => _proteger(
    () => _bd.collection('usuarios').doc(uid).set({
      'nombre': usuario.nombre,
      'correo': usuario.correo,
      'rol': usuario.rol.name,
      'telefono': usuario.telefono,
      'sector': usuario.sector,
    }),
  );

  PerfilProductor _perfilDe(Map<String, dynamic> d) => PerfilProductor(
    nombreLocal: d['nombre_local'] as String? ?? '',
    tipo: d['tipo'] as String? ?? 'Otro',
    origen: d['origen'] as String? ?? '',
    historia: d['historia'] as String? ?? '',
    telefono: d['telefono'] as String? ?? '',
  );

  @override
  Future<PerfilProductor?> leerPerfil(String uid) => _proteger(() async {
    final d = (await _bd.collection('productores').doc(uid).get()).data();
    return d == null ? null : _perfilDe(d);
  });

  @override
  Future<void> guardarPerfil(String uid, PerfilProductor perfil) => _proteger(
    () => _bd.collection('productores').doc(uid).set({
      'nombre_local': perfil.nombreLocal,
      'tipo': perfil.tipo,
      'origen': perfil.origen,
      'historia': perfil.historia,
      'telefono': perfil.telefono,
    }),
  );

  @override
  Future<List<({String uid, PerfilProductor perfil})>> perfiles() => _proteger(
    () async {
      final r = await _bd.collection('productores').get();
      return [
        for (final doc in r.docs) (uid: doc.id, perfil: _perfilDe(doc.data())),
      ];
    },
  );

  @override
  Future<void> guardarProducto(String uid, Producto producto) => _proteger(
    () => _bd.collection('productos').doc(producto.id).set({
      ...producto.toJson(),
      'uid': uid,
      'creado': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> eliminarProducto(String uid, String id) =>
      // Borrado lógico: el documento se queda, con la marca y la fecha.
      _proteger(
        () => _bd.collection('productos').doc(id).update({
          'eliminado': true,
          'eliminado_en': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> renombrarProductos(String uid, String nombreLocal) =>
      _proteger(() async {
        final r = await _bd
            .collection('productos')
            .where('uid', isEqualTo: uid)
            .get();
        final lote = _bd.batch();
        var cambios = 0;
        for (final doc in r.docs) {
          if (doc.data()['productor'] == nombreLocal) continue;
          lote.update(doc.reference, {'productor': nombreLocal});
          cambios++;
        }
        if (cambios > 0) await lote.commit();
      });

  @override
  Future<List<({String uid, Producto producto})>> productos() =>
      _proteger(() async {
        final r = await _bd
            .collection('productos')
            .orderBy('creado', descending: true)
            .get();
        return [
          for (final doc in r.docs)
            // Los eliminados siguen guardados, pero no se muestran.
            if (doc.data()['eliminado'] != true)
              (
                uid: doc.data()['uid'] as String? ?? '',
                producto: Producto.fromJson(doc.data()),
              ),
        ];
      });
}
