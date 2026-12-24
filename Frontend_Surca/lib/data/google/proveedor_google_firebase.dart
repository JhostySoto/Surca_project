import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../api_simulada.dart';
import '../nube/nube.dart';
import '../nube/nube_api.dart';
import '../nube/nube_firestore.dart';
import '../servicio_cuentas.dart';
import 'proveedor_google.dart';
import '../../l10n/traductor.dart';

/// Datos de la app web de Firebase. Se pasan al arrancar con
/// `--dart-define-from-file=firebase_web.json` (no se suben a Git).
const _claveWeb = String.fromEnvironment('FIREBASE_API_KEY');
const _appWeb = String.fromEnvironment('FIREBASE_APP_ID');
const _proyectoWeb = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _envioWeb = String.fromEnvironment('FIREBASE_SENDER_ID');

/// Prepara Firebase y deja listo el inicio con Google, en Android y en la web.
///
/// Android necesita `android/app/google-services.json` y la web,
/// `firebase_web.json`. Sin ese archivo no se activa:
/// en modo de desarrollo se usa una cuenta de Google SIMULADA para probar el
/// flujo, y en la versión que se publica no aparece el botón.
Future<void> prepararGoogle() async {
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final web = kIsWeb && _claveWeb.isNotEmpty;
  if (android || web) {
    try {
      if (web) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: _claveWeb,
            appId: _appWeb,
            projectId: _proyectoWeb,
            messagingSenderId: _envioWeb,
            authDomain: '$_proyectoWeb.firebaseapp.com',
          ),
        );
      } else {
        await Firebase.initializeApp();
        await GoogleSignIn.instance.initialize();
      }
      // Los correos de activación llegan en español.
      await FirebaseAuth.instance.setLanguageCode('es');
      ProveedorGoogle.instancia = web ? _GoogleEnWeb() : _GoogleConFirebase();
      // Con Firebase listo, lo que se registre queda guardado en línea: en la
      // API de Surca si se indicó su dirección, y si no en Firestore.
      Nube.instancia = direccionApi.isEmpty
          ? NubeFirestore()
          : NubeApi(direccionApi);
      return;
    } catch (e) {
      debugPrint('Firebase no está configurado: {0}'.trCon([e]));
      // En la versión publicada no se guarda nada solo en memoria sin avisar.
      if (!kDebugMode) ServicioCuentas.instancia.sinServidor = true;
    }
  }
  if (kDebugMode) ProveedorGoogle.instancia = const GoogleSimulado();
}

class _GoogleConFirebase implements ProveedorGoogle {
  @override
  bool get disponible => true;

  @override
  Future<CuentaGoogle?> entrar() async {
    try {
      final cuenta = await GoogleSignIn.instance.authenticate();
      final credencial = GoogleAuthProvider.credential(
        idToken: cuenta.authentication.idToken,
      );
      final resultado = await FirebaseAuth.instance.signInWithCredential(
        credencial,
      );
      final usuario = resultado.user;
      return CuentaGoogle(
        nombre: usuario?.displayName ?? cuenta.displayName ?? '',
        correo: usuario?.email ?? cuenta.email,
        uid: usuario?.uid,
      );
    } on GoogleSignInException catch (e) {
      // Cerrar la ventana no es un error.
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw ApiException('No pudimos entrar con Google. Intenta otra vez.'.tr);
    } on FirebaseAuthException {
      throw ApiException('No pudimos entrar con Google. Intenta otra vez.'.tr);
    }
  }

  @override
  Future<void> salir() async {
    try {
      await GoogleSignIn.instance.signOut();
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Si falla, la sesión de la app ya se cerró.
    }
  }
}

/// En el navegador, Google se abre en una ventana de Firebase.
class _GoogleEnWeb implements ProveedorGoogle {
  @override
  bool get disponible => true;

  @override
  Future<CuentaGoogle?> entrar() async {
    try {
      final resultado = await FirebaseAuth.instance.signInWithPopup(
        GoogleAuthProvider(),
      );
      final usuario = resultado.user;
      return CuentaGoogle(
        nombre: usuario?.displayName ?? '',
        correo: usuario?.email ?? '',
        uid: usuario?.uid,
      );
    } on FirebaseAuthException catch (e) {
      // Cerrar la ventana no es un error.
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return null;
      }
      throw ApiException('No pudimos entrar con Google. Intenta otra vez.'.tr);
    }
  }

  @override
  Future<void> salir() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {
      // Si falla, la sesión de la app ya se cerró.
    }
  }
}
