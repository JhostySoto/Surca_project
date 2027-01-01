import 'package:flutter/material.dart';

import 'aviso_flotante.dart';

import '../tema/tema_app.dart';
import '../models/usuario.dart';
import '../data/servicio_cuentas.dart';
import '../screens/admin_screen.dart';
import '../screens/catalogo_screen.dart';
import '../screens/datos_productor_screen.dart';
import '../screens/verificar_correo_screen.dart';
import '../screens/mi_catalogo_screen.dart';
import '../screens/repartidor_screen.dart';
import '../screens/welcome_screen.dart';
import 'bienvenida_entrada.dart';
import 'estilo_acceso.dart';
import '../l10n/textos.dart';
import '../screens/documento_legal_screen.dart';
import '../legal/documentos.dart';

/// Lleva a la pantalla principal según el tipo de cuenta, dejando la bienvenida
/// debajo para poder volver.
///
/// Quien se registró con correo y todavía no activó su cuenta pasa antes por la
/// pantalla que le pide abrir el enlace que le llegó.
///
/// Un productor que todavía no llenó los datos de su local pasa primero por esa
/// pantalla, para que los compradores puedan ver quién es.
///
/// Al ingresar, todos menos el consumidor ven la apertura; [saludar] se apaga
/// cuando la sesión ya estaba abierta.
void entrarSegunRol(BuildContext context, Rol rol, {bool saludar = true}) {
  final String destino;
  if (ServicioCuentas.instancia.correoPendiente) {
    destino = VerificarCorreoScreen.ruta;
  } else if (rol == Rol.admin || rol == Rol.superadmin) {
    destino = AdminScreen.ruta;
  } else if (rol == Rol.repartidor) {
    destino = RepartidorScreen.ruta;
  } else if (rol == Rol.comprador) {
    destino = CatalogoScreen.ruta;
  } else if (ServicioCuentas.instancia.perfilProductor == null) {
    destino = DatosProductorScreen.ruta;
  } else {
    destino = MiCatalogoScreen.ruta;
  }
  final capa = Overlay.of(context, rootOverlay: true);
  Navigator.of(context).pushNamedAndRemoveUntil(
    destino,
    (ruta) => ruta.settings.name == WelcomeScreen.ruta,
  );
  if (saludar && destino != VerificarCorreoScreen.ruta) {
    BienvenidaEntrada.mostrar(capa, rol: rol);
  }
}

/// Borde fino de los campos en las pantallas de entrada, siempre claras.
const bordeCampoClaro = ColoresMarca.bordeCampo;

/// Campo de texto con el estilo de los formularios de la app.
InputDecoration decoracionCampo(
  BuildContext context,
  String etiqueta, {
  Widget? sufijo,
  String? ayuda,
  IconData? icono,
  bool siempreClaro = false,
  bool pildora = false,
  String? pista,
}) {
  // Con el teléfono en oscuro, los campos siguen al tema.
  final claro =
      siempreClaro && Theme.of(context).brightness == Brightness.light;
  if (EstiloAcceso.enTarjeta(context)) {
    final paleta = EstiloAcceso.de(context);
    OutlineInputBorder linea(Color color, [double ancho = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: ancho),
        );
    // El nombre flota sobre el borde al escribir; la pista sale al tocar.
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: TextStyle(fontSize: 14.5, color: paleta.pista),
      floatingLabelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: paleta.verde,
      ),
      hintText: pista,
      // Más tenue que lo escrito, para que no parezca un dato puesto.
      hintStyle: TextStyle(fontSize: 14.5, color: paleta.pista),
      helperText: ayuda,
      suffixIcon: sufijo,
      isDense: true,
      filled: true,
      fillColor: paleta.tarjeta,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: linea(paleta.borde),
      enabledBorder: linea(paleta.borde),
      focusedBorder: linea(paleta.verde, 1.6),
    );
  }
  return InputDecoration(
    labelText: etiqueta,
    helperText: ayuda,
    prefixIcon: icono == null ? null : Icon(icono),
    suffixIcon: sufijo,
    filled: true,
    fillColor: claro
        ? ColoresMarca.blanco
        : Theme.of(context).colorScheme.surfaceContainerLow,
    // Con ícono (ingreso y registro) los campos van algo más bajos.
    contentPadding: icono == null
        ? null
        : const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
    // En píldora no lleva borde: el campo blanco resalta solo sobre el paisaje.
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(pildora ? 30 : 16),
      borderSide: pildora ? BorderSide.none : const BorderSide(),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(pildora ? 30 : 16),
      borderSide: pildora
          ? BorderSide.none
          : BorderSide(
              color: claro
                  ? bordeCampoClaro
                  : Theme.of(context).colorScheme.outline,
            ),
    ),
  );
}

/// Campo de contraseña con el botón para verla u ocultarla.
class CampoContrasena extends StatefulWidget {
  const CampoContrasena({
    super.key,
    required this.controlador,
    required this.validar,
    this.ayuda,
  });

  final TextEditingController controlador;
  final String? Function(String?) validar;
  final String? ayuda;

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _oculta = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      obscureText: _oculta,
      validator: widget.validar,
      decoration: decoracionCampo(
        context,
        siempreClaro: true,
        context.textos.accesoContrasena,
        pista: '••••••••',
        icono: Icons.lock_outline_rounded,
        ayuda: widget.ayuda,
        sufijo: IconButton(
          tooltip: _oculta
              ? context.textos.accesoVerContrasena
              : context.textos.accesoOcultarContrasena,
          icon: Icon(
            _oculta ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _oculta = !_oculta),
        ),
      ),
    );
  }
}

/// Valida que el correo tenga una forma correcta.
String? validarCorreo(BuildContext context, String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return context.textos.accesoEscribeCorreo;
  // Solo lo que de verdad lleva un correo: sin espacios, etiquetas ni comillas
  // dobles, y sin puntos seguidos.
  final formato = RegExp(
    r"^[A-Za-z0-9_%+'-]+(\.[A-Za-z0-9_%+'-]+)*"
    r'@([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$',
  );
  if (texto.length > 254 || !formato.hasMatch(texto)) {
    return context.textos.accesoRevisaCorreo;
  }
  return null;
}

/// Botón principal que muestra un indicador mientras se envía.
class BotonEnviar extends StatelessWidget {
  const BotonEnviar({
    super.key,
    required this.texto,
    required this.enviando,
    required this.alPulsar,
    this.icono,
    this.pildora = false,
    this.amarillo = false,
  });

  /// En amarillo, como en el ingreso y el registro.
  final bool amarillo;

  /// Extremos del todo redondos, como en el ingreso.
  final bool pildora;

  /// Ícono a la derecha del texto.
  final IconData? icono;
  final String texto;
  final bool enviando;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final tarjeta = EstiloAcceso.enTarjeta(context);
    return SizedBox(
      width: double.infinity,
      height: tarjeta
          ? 48
          : amarillo
          ? 48
          : pildora
          ? 56
          : 60,
      child: FilledButton(
        onPressed: enviando ? null : alPulsar,
        style: FilledButton.styleFrom(
          backgroundColor: amarillo
              ? const Color(0xFFF2C230)
              : tarjeta
              ? EstiloAcceso.de(context).verde
              : null,
          // Letra oscura sobre el amarillo, para que se lea bien.
          foregroundColor: amarillo
              ? const Color(0xFF2E2300)
              : tarjeta
              ? EstiloAcceso.de(context).sobreVerde
              : null,
          elevation: tarjeta ? 0 : 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              tarjeta
                  ? 8
                  : pildora
                  ? 30
                  : 18,
            ),
          ),
        ),
        child: enviando
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      texto,
                      style: TextStyle(
                        fontSize: tarjeta
                            ? 16
                            : amarillo
                            ? 18
                            : 20,
                        fontWeight: tarjeta ? FontWeight.w600 : FontWeight.w700,
                      ),
                    ),
                  ),
                  if (icono != null) ...[
                    const SizedBox(width: 10),
                    Icon(icono),
                  ],
                ],
              ),
      ),
    );
  }
}

/// Abre la política de privacidad, que explica qué se hace con los datos
/// personales y por cuánto tiempo se guardan.
void verAvisoDatos(BuildContext context) =>
    DocumentoLegalScreen.abrir(context, TipoLegal.privacidad);

/// Muestra un error como aviso arriba de la pantalla.
void mostrarError(BuildContext context, String mensaje) {
  // Un error sin mensaje se calla a propósito (ver [CorreoEnUso]).
  if (mensaje.isEmpty) return;
  mostrarAvisoFlotante(context, mensaje, tipo: TipoAviso.error);
}
