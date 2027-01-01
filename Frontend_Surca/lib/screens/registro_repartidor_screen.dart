import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/aviso_flotante.dart';

import 'package:flutter/services.dart';

import '../data/api_simulada.dart';
import '../data/control_repartidor.dart';
import '../data/nube/nube.dart';
import '../data/servicio_cuentas.dart';
import '../models/usuario.dart';
import '../theme/app_theme.dart';
import '../widgets/ancho_maximo.dart';
import '../widgets/repartidor/foto_documento.dart';
import '../widgets/escalonado.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/repartidor/perfil_repartidor.dart';
import '../widgets/selector_canton.dart';
import '../widgets/repartidor/colores_registro.dart';
import '../widgets/repartidor/ilustracion_repartidor.dart';
import '../widgets/repartidor/panel_marca.dart';
import '../widgets/repartidor/fondo_registro.dart';
import '../widgets/repartidor/linea_de_tiempo.dart';
import '../widgets/repartidor/tarjeta_opcion.dart';
import 'documento_legal_screen.dart';
import 'login_screen.dart';
import 'repartidor_screen.dart';
import 'welcome_screen.dart';
import '../l10n/traductor.dart';
import '../widgets/legal/texto_aceptacion.dart';
import '../legal/documentos.dart';
import '../l10n/textos.dart';

/// Vehículo con el que se reparte. Los de motor piden placa y licencia.
enum Vehiculo {
  moto('Moto', 'Recomendado', Icons.two_wheeler_rounded, conMotor: true),
  bicicleta(
    'Bicicleta',
    'Ecológico',
    Icons.pedal_bike_rounded,
    conMotor: false,
  ),
  auto(
    'Auto o camioneta',
    'Mayor capacidad',
    Icons.local_shipping_outlined,
    conMotor: true,
  );

  const Vehiculo(
    this._etiqueta,
    this._nota,
    this.icono, {
    required this.conMotor,
  });

  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;

  /// Como se guarda en la base: siempre en español.
  String get guardado => _etiqueta;
  final String _nota;
  String get nota => _nota.tr;
  final IconData icono;
  final bool conMotor;
}

/// Turno en que se puede repartir.
enum Turno {
  manana('Mañana', '07:00 – 12:00', Icons.wb_twilight_rounded),
  tarde('Tarde', '12:00 – 18:00', Icons.wb_sunny_outlined),
  noche('Noche', '18:00 – 21:00', Icons.nightlight_outlined);

  const Turno(this._etiqueta, this.horas, this.icono);

  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
  final String horas;
  final IconData icono;
}

/// Registro del repartidor, aparte del de comprador y productor porque pide
/// otros datos. Va en tres pasos sobre una línea de tiempo. Con servidor crea
/// la cuenta y guarda los datos; sin él es una prueba y no se guarda nada.
class RegistroRepartidorScreen extends StatefulWidget {
  const RegistroRepartidorScreen({super.key});

  static const ruta = '/registro-repartidor';

  @override
  State<RegistroRepartidorScreen> createState() =>
      _RegistroRepartidorScreenState();
}

class _RegistroRepartidorScreenState extends State<RegistroRepartidorScreen>
    with SingleTickerProviderStateMixin {
  /// Entrada de los campos de cada paso, como en el ingreso del teléfono.
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );

  @override
  void initState() {
    super.initState();
    // Si se abre directo (o se recarga la página), el servidor todavía puede
    // estar conectándose: al terminar aparece la contraseña y se guarda.
    ServicioCuentas.instancia.listo?.then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrada.value = 1;
    } else if (_entrada.isDismissed) {
      _entrada.forward();
    }
  }

  Widget _entra(int orden, Widget child) =>
      Escalonado(presencia: _entrada, orden: orden, lado: -1, child: child);

  static List<(String, IconData)> get _pasos => [
    ('Tus datos'.tr, Icons.person_outline_rounded),
    ('Tu vehículo'.tr, Icons.two_wheeler_rounded),
    ('Horario'.tr, Icons.schedule_rounded),
  ];

  /// Un formulario por paso: al continuar se revisa solo lo que se ve.
  final _formularios = [for (var i = 0; i < 3; i++) GlobalKey<FormState>()];
  final _nombre = TextEditingController();
  final _cedula = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _placa = TextEditingController();
  final _contrasena = TextEditingController();
  bool _enviando = false;

  /// Si hay un servidor que guarde la cuenta.
  bool get _conServidor => Nube.instancia is NubeConRepartidor;
  final _turnos = <Turno>{};

  /// "Cantón, Provincia" donde va a repartir.
  String _ubicacion = '';
  int _paso = 0;
  Vehiculo _vehiculo = Vehiculo.moto;
  bool _licencia = false;
  bool _aceptaTerminos = false;
  bool _aceptaPrivacidad = false;
  bool _oculta = true;

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _cedula,
      _correo,
      _telefono,
      _placa,
      _contrasena,
    ]) {
      c.dispose();
    }
    _entrada.dispose();
    super.dispose();
  }

  void _irA(int paso) {
    FocusScope.of(context).unfocus();
    quitarAviso();
    setState(() => _paso = paso);
    if (!MediaQuery.disableAnimationsOf(context)) _entrada.forward(from: 0);
  }

  /// Lo que no es un campo del formulario y todavía falta en este paso.
  String? get _falta => switch (_paso) {
    1 when _vehiculo.conMotor && !_licencia =>
      'Para repartir con motor necesitas licencia vigente.'.tr,
    2 when _turnos.isEmpty => 'Elige al menos un horario.'.tr,
    2 when !_aceptaTerminos || !_aceptaPrivacidad =>
      context.textos.legalAceptaParaContinuar,
    _ => null,
  };

  void _continuar() {
    final sinFotos =
        _paso == 1 &&
        _conRevision &&
        (_fotoVehiculo == null ||
            _fotoVehiculo2 == null ||
            (_vehiculo.conMotor && _fotoLicencia == null));
    if (sinFotos) setState(() => _faltanFotos = true);
    if (!_formularios[_paso].currentState!.validate() || sinFotos) {
      mostrarError(context, 'Revisa los campos marcados.'.tr);
      return;
    }
    final falta = _falta;
    if (falta != null) {
      mostrarError(context, falta);
      return;
    }
    if (_paso < _pasos.length - 1) {
      _irA(_paso + 1);
      return;
    }
    if (_conServidor) {
      _crearCuenta();
      return;
    }
    final nombre = _nombre.text.trim();
    AlmacenRepartidor.guardar(nombre, (
      nombre: nombre,
      celular: _telefono.text,
      sector: _ubicacion,
      foto: null,
    ));
    mostrarAvisoFlotante(context, 'Registro de repartidor listo (simulado)'.tr);
    // Sin flecha para regresar: ya quedó dentro de la vista del repartidor.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => RepartidorScreen(nombre: nombre)),
      (_) => false,
    );
  }

  /// Crea la cuenta de repartidor y guarda sus datos.
  Future<void> _crearCuenta() async {
    if (_enviando) return;
    setState(() => _enviando = true);
    final cuentas = ServicioCuentas.instancia;
    try {
      await cuentas.registrar(
        nombre: _nombre.text.trim(),
        correo: _correo.text,
        contrasena: _contrasena.text,
        rol: Rol.repartidor,
      );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _enviando = false);
        mostrarError(context, e.mensaje);
      }
      return;
    }
    String? pendiente;
    try {
      await (Nube.instancia! as NubeConRepartidor).guardarRepartidor(
        (
          telefono: _telefono.text,
          sector: _ubicacion,
          vehiculo: _vehiculo.guardado,
          cilindraje: '',
          placa: _vehiculo.conMotor ? _placa.text.trim() : '',
        ),
        licencia: _vehiculo.conMotor && _licencia,
        turnos: [for (final turno in _turnos) turno.name],
        cedula: _cedula.text,
      );
      final nube = Nube.instancia;
      if (nube is NubeConRevision) {
        if (_fotoVehiculo != null) {
          await nube.subirDocumento('vehiculo', _fotoVehiculo!);
        }
        if (_vehiculo.conMotor && _fotoLicencia != null) {
          await nube.subirDocumento('licencia', _fotoLicencia!);
        }
        if (_fotoVehiculo2 != null) {
          await nube.subirDocumento('vehiculo2', _fotoVehiculo2!);
        }
      }
    } on ApiException {
      // La cuenta ya existe: lo que falta se completa desde el perfil.
      pendiente = 'Tu cuenta se creó, pero faltó guardar tus datos. Complétalos en tu perfil.'
          .tr;
    }
    if (!mounted) return;
    if (pendiente != null) mostrarError(context, pendiente);
    entrarSegunRol(context, Rol.repartidor);
  }

  /// Sale del registro, a donde se estaba antes.
  void _salir() {
    quitarAviso();
    final navegador = Navigator.of(context);
    if (navegador.canPop()) {
      navegador.pop();
    } else {
      navegador.pushNamedAndRemoveUntil(WelcomeScreen.ruta, (_) => false);
    }
  }

  void _ayuda() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ayuda'.tr),
        content: Text(
          _conServidor
              ? 'Son tres pasos: tus datos, tu vehículo y tu horario. Puedes '
                        'volver a un paso hecho tocándolo en la línea de tiempo.'
                    .tr
              : 'Son tres pasos: tus datos, tu vehículo y tu horario. Puedes volver '
                        'a un paso hecho tocándolo en la línea de tiempo. Es una versión de '
                        'prueba: nada se envía ni se guarda.'
                    .tr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Entendido'.tr),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _borde(Color color, [double ancho = 1.2]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: ancho),
      );

  /// En el teléfono los campos van más juntos para ver más de una vez.
  bool _compacto = false;

  /// El espacio entre un campo y el siguiente.
  double get _entreCampos => _compacto ? 14 : 22;

  /// Las fotos de evidencia; solo se piden si hay un servidor que las revise.
  Uint8List? _fotoVehiculo;
  Uint8List? _fotoVehiculo2;
  Uint8List? _fotoLicencia;
  bool _faltanFotos = false;

  bool get _conRevision => _conServidor && Nube.instancia is NubeConRevision;

  Widget _fotos(bool ancho) {
    final vehiculo = FotoDocumento(
      key: const Key('foto_vehiculo'),
      titulo: _vehiculo.conMotor
          ? 'Foto del vehículo (con la placa)'.tr
          : 'Bicicleta de frente'.tr,
      foto: _fotoVehiculo,
      falta: _faltanFotos,
      alElegir: (f) => setState(() => _fotoVehiculo = f),
    );
    final otra = FotoDocumento(
      key: const Key('foto_vehiculo2'),
      titulo: _vehiculo.conMotor
          ? 'Vehículo de lado'.tr
          : 'Bicicleta de lado'.tr,
      foto: _fotoVehiculo2,
      falta: _faltanFotos,
      alElegir: (f) => setState(() => _fotoVehiculo2 = f),
    );
    final delVehiculo = _pareja(ancho, vehiculo, otra);
    if (!_vehiculo.conMotor) return delVehiculo;
    final licencia = FotoDocumento(
      key: const Key('foto_licencia'),
      titulo: 'Foto de tu licencia'.tr,
      foto: _fotoLicencia,
      falta: _faltanFotos,
      alElegir: (f) => setState(() => _fotoLicencia = f),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        delVehiculo,
        SizedBox(height: _entreCampos),
        licencia,
      ],
    );
  }

  InputDecoration _decoracion(String nombre, IconData icono, String ejemplo) {
    final error = Theme.of(context).colorScheme.error;
    return InputDecoration(
      labelText: nombre,
      labelStyle: const TextStyle(color: ColoresRegistro.suave, fontSize: 14),
      floatingLabelStyle: const TextStyle(
        color: ColoresRegistro.verde,
        fontWeight: FontWeight.w600,
      ),
      hintText: ejemplo.isEmpty ? null : ejemplo,
      hintStyle: const TextStyle(color: ColoresRegistro.suave, fontSize: 14),
      prefixIcon: Icon(icono, color: ColoresRegistro.suave, size: 20),
      filled: true,
      fillColor: ColoresRegistro.campo,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(vertical: _compacto ? 13 : 15),
      border: _borde(ColoresRegistro.borde),
      enabledBorder: _borde(ColoresRegistro.borde),
      focusedBorder: _borde(ColoresRegistro.verde, 2),
      errorBorder: _borde(error),
      focusedErrorBorder: _borde(error, 2),
    );
  }

  Widget _campo(
    String clave,
    String rotulo,
    IconData icono,
    String ejemplo,
    TextEditingController controlador, {
    required String? Function(String?) validar,
    TextInputType? teclado,
    List<TextInputFormatter>? filtros,
    TextCapitalization mayusculas = TextCapitalization.none,
  }) => TextFormField(
    key: Key(clave),
    controller: controlador,
    keyboardType: teclado,
    inputFormatters: filtros,
    textCapitalization: mayusculas,
    textInputAction: TextInputAction.next,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: validar,
    decoration: _decoracion(rotulo, icono, ejemplo),
  );

  /// Dos campos lado a lado; en pantalla angosta, uno debajo del otro.
  Widget _pareja(bool ancho, Widget uno, Widget dos) => ancho
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: uno),
            const SizedBox(width: 18),
            Expanded(child: dos),
          ],
        )
      : Column(
          children: [
            uno,
            SizedBox(height: _entreCampos),
            dos,
          ],
        );

  Widget _casilla(String texto, bool valor, ValueChanged<bool> alCambiar) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: valor,
            activeColor: ColoresRegistro.verde,
            checkColor: ColoresRegistro.panel,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            onChanged: (v) => setState(() => alCambiar(v ?? false)),
          ),
          Flexible(
            child: GestureDetector(
              onTap: () => setState(() => alCambiar(!valor)),
              child: Text(texto, style: const TextStyle(fontSize: 14)),
            ),
          ),
        ],
      );

  static List<TextInputFormatter> _soloNumeros() => [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(10),
  ];

  Widget _datos(bool ancho) => Column(
    children: [
      _pareja(
        ancho,
        _entra(
          0,
          _campo(
            'repartidor_nombre',
            'Nombre y apellido'.tr,
            Icons.person_outline_rounded,
            'Tu nombre y apellido'.tr,
            _nombre,
            mayusculas: TextCapitalization.words,
            filtros: filtrosNombre(),
            validar: controlarNombre,
          ),
        ),
        _entra(
          1,
          _campo(
            'repartidor_cedula',
            'Cédula de identidad'.tr,
            Icons.badge_outlined,
            '10 números'.tr,
            _cedula,
            teclado: TextInputType.number,
            filtros: _soloNumeros(),
            validar: controlarCedula,
          ),
        ),
      ),
      SizedBox(height: _entreCampos),
      _pareja(
        ancho,
        _entra(
          2,
          _campo(
            'repartidor_correo',
            'Correo electrónico'.tr,
            Icons.mail_outline_rounded,
            'nombre@ejemplo.com',
            _correo,
            teclado: TextInputType.emailAddress,
            validar: (v) => validarCorreo(context, v),
          ),
        ),
        _entra(
          3,
          _campo(
            'repartidor_telefono',
            'Celular'.tr,
            Icons.phone_iphone_rounded,
            '09 y ocho números más'.tr,
            _telefono,
            teclado: TextInputType.phone,
            filtros: _soloNumeros(),
            validar: controlarCelular,
          ),
        ),
      ),
      if (_conServidor) ...[
        SizedBox(height: _entreCampos),
        _entra(
          4,
          TextFormField(
            key: const Key('repartidor_contrasena'),
            controller: _contrasena,
            obscureText: _oculta,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (v) => (v ?? '').length < 8
                ? context.textos.accesoContrasenaCorta
                : null,
            decoration:
                _decoracion(
                  context.textos.accesoContrasena,
                  Icons.lock_outline_rounded,
                  '••••••••',
                ).copyWith(
                  helperText: context.textos.accesoMinimoCaracteres,
                  suffixIcon: IconButton(
                    tooltip: _oculta
                        ? context.textos.accesoVerContrasena
                        : context.textos.accesoOcultarContrasena,
                    icon: Icon(
                      _oculta
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: ColoresRegistro.suave,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _oculta = !_oculta),
                  ),
                ),
          ),
        ),
      ],
    ],
  );

  Widget _tarjetaVehiculo(Vehiculo v) => TarjetaOpcion(
    elegida: v == _vehiculo,
    alTocar: () => setState(() => _vehiculo = v),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(v.icono, size: 26, color: ColoresRegistro.verde),
        const SizedBox(height: 2),
        Text(
          v.etiqueta,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        Text(
          v.nota,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: ColoresRegistro.suave),
        ),
      ],
    ),
  );

  Widget _transporte(bool ancho) {
    final donde = KeyedSubtree(
      key: const Key('repartidor_sector'),
      child: SelectorCanton(
        valor: _ubicacion,
        alCambiar: (v) => _ubicacion = v,
        obligatorio: true,
        enFila: ancho,
        decoracion: (nombre, icono) => _decoracion(nombre, icono, ''),
      ),
    );
    final placa = _campo(
      'repartidor_placa',
      'Número de placa'.tr,
      Icons.pin_outlined,
      'ABC-1234 o AB123C'.tr,
      _placa,
      mayusculas: TextCapitalization.characters,
      filtros: [
        TextInputFormatter.withFunction(
          (_, nuevo) => nuevo.copyWith(text: nuevo.text.toUpperCase()),
        ),
        FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9-]')),
        LengthLimitingTextInputFormatter(8),
      ],
      validar: controlarPlaca,
    );
    final licencia = _casilla(
      'Tengo licencia de conducir vigente'.tr,
      _licencia,
      (v) => _licencia = v,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _entra(
          0,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final v in Vehiculo.values) ...[
                  if (v != Vehiculo.values.first) const SizedBox(width: 16),
                  Expanded(child: _tarjetaVehiculo(v)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (_vehiculo.conMotor) ...[
          _pareja(
            ancho,
            _entra(1, placa),
            _entra(
              2,
              // La casilla queda a la altura de la caja de la placa.
              Padding(
                padding: EdgeInsets.only(top: ancho ? 8 : 0),
                child: Align(alignment: Alignment.centerLeft, child: licencia),
              ),
            ),
          ),
          const SizedBox(height: 22),
        ],
        _entra(3, donde),
        if (_conRevision) ...[
          SizedBox(height: _entreCampos),
          _entra(3, _fotos(ancho)),
        ],
      ],
    );
  }

  Widget _tarjetaTurno(Turno turno) {
    final elegido = _turnos.contains(turno);
    return TarjetaOpcion(
      elegida: elegido,
      alTocar: () =>
          setState(() => elegido ? _turnos.remove(turno) : _turnos.add(turno)),
      child: Row(
        children: [
          Icon(turno.icono, size: 26, color: ColoresRegistro.verde),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  turno.etiqueta,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  turno.horas,
                  style: const TextStyle(
                    fontSize: 12,
                    color: ColoresRegistro.suave,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            elegido
                ? Icons.check_circle_rounded
                : Icons.check_box_outline_blank_rounded,
            size: 22,
            color: elegido ? ColoresRegistro.verde : ColoresRegistro.borde,
          ),
        ],
      ),
    );
  }

  Widget _horario(bool ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final turno in Turno.values) ...[
        if (!ancho && turno != Turno.values.first) const SizedBox(height: 14),
        if (!ancho) _entra(turno.index, _tarjetaTurno(turno)),
      ],
      if (ancho)
        Row(
          children: [
            for (final turno in Turno.values) ...[
              if (turno != Turno.values.first) const SizedBox(width: 16),
              Expanded(child: _entra(turno.index, _tarjetaTurno(turno))),
            ],
          ],
        ),
      const SizedBox(height: 26),
      _entra(
        3,
        _casillaLegal(
          const Key('repartidor_acepta'),
          TipoLegal.terminos,
          _aceptaTerminos,
          (v) => setState(() => _aceptaTerminos = v),
        ),
      ),
      _entra(
        4,
        _casillaLegal(
          const Key('repartidor_acepta_privacidad'),
          TipoLegal.privacidad,
          _aceptaPrivacidad,
          (v) => setState(() => _aceptaPrivacidad = v),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'Más adelante podrás cambiar tus horarios desde tu perfil.'.tr,
        style: const TextStyle(fontSize: 12, color: ColoresRegistro.suave),
      ),
    ],
  );

  Widget _casillaLegal(
    Key clave,
    TipoLegal tipo,
    bool valor,
    ValueChanged<bool> alCambiar,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Checkbox(
          key: clave,
          value: valor,
          activeColor: ColoresRegistro.verde,
          checkColor: ColoresRegistro.panel,
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: (v) => alCambiar(v ?? false),
        ),
        Flexible(child: TextoAceptacion(tipo)),
      ],
    ),
  );

  Widget _botones() {
    final ultimo = _paso == _pasos.length - 1;
    return Row(
      children: [
        if (_paso > 0) ...[
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _irA(_paso - 1),
              style: OutlinedButton.styleFrom(
                foregroundColor: ColoresRegistro.verde,
                side: const BorderSide(color: ColoresRegistro.borde),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              label: Text('Atrás'.tr, style: const TextStyle(fontSize: 15)),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _continuar,
              style: FilledButton.styleFrom(
                backgroundColor: ColoresRegistro.amarillo,
                foregroundColor: ColoresRegistro.texto,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                ultimo ? Icons.check_rounded : Icons.arrow_forward_rounded,
                size: 20,
              ),
              label: Text(
                ultimo ? 'Registrarme'.tr : 'Continuar'.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _enlace(String texto, VoidCallback alPulsar, {bool fuerte = false}) =>
      TextButton(
        onPressed: alPulsar,
        style: TextButton.styleFrom(
          foregroundColor: fuerte
              ? ColoresRegistro.verde
              : ColoresRegistro.suave,
          minimumSize: const Size(48, 32),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14.5,
            fontWeight: fuerte ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        child: Text(texto),
      );

  /// El título, los pasos y el formulario, sobre el panel blanco.
  Widget _formulario() => LayoutBuilder(
    builder: (context, espacio) {
      final ancho = espacio.maxWidth >= 440;
      _compacto = !ancho;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Registro de repartidor'.tr,
            style: TextStyle(
              fontSize: ancho ? 28 : 23,
              fontWeight: FontWeight.w700,
              color: ColoresRegistro.verde,
            ),
          ),
          Text(
            switch (_paso) {
              0 => 'Paso 1: Información personal'.tr,
              1 => 'Paso 2: Tu vehículo'.tr,
              _ => 'Paso 3: Tu horario'.tr,
            },
            style: const TextStyle(fontSize: 14, color: ColoresRegistro.verde),
          ),
          SizedBox(height: 14),
          LineaDeTiempo(pasos: _pasos, actual: _paso, alVolver: _irA),
          SizedBox(height: 18),
          Form(
            key: _formularios[_paso],
            child: switch (_paso) {
              0 => _datos(ancho),
              1 => _transporte(ancho),
              _ => _horario(ancho),
            },
          ),
          SizedBox(height: 20),
          _botones(),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '¿Ya tienes cuenta?'.tr,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: ColoresRegistro.suave,
                ),
              ),
              _enlace(
                'Inicia sesión'.tr,
                () => Navigator.of(context).pushNamed(LoginScreen.ruta),
                fuerte: true,
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _enlace(
                context.textos.legalTerminos,
                () => DocumentoLegalScreen.abrir(context, TipoLegal.terminos),
              ),
              const Text('•', style: TextStyle(color: ColoresRegistro.suave)),
              _enlace('Centro de ayuda'.tr, _ayuda),
            ],
          ),
        ],
      );
    },
  );

  /// El formulario siempre en claro, con los colores del ingreso.
  Widget _enBlanco(Widget child) {
    final tema = Theme.of(context);
    return Theme(
      data: tema.copyWith(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: ColoresRegistro.verde,
          onSurface: ColoresRegistro.texto,
          onSurfaceVariant: ColoresRegistro.suave,
          outline: ColoresRegistro.borde,
          outlineVariant: ColoresRegistro.borde,
        ),
        textTheme: tema.textTheme.apply(
          bodyColor: ColoresRegistro.texto,
          displayColor: ColoresRegistro.texto,
        ),
      ),
      child: Material(color: ColoresRegistro.panel, child: child),
    );
  }

  /// Cuánto se achica la tarjeta en computadora, con todo lo que lleva dentro.
  static const _escala = .9;

  /// Computadora: la tarjeta partida en dos.
  Widget _amplio() => Stack(
    children: [
      const Positioned.fill(child: FondoRegistro()),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, espacio) {
              // Se arma a tamaño grande y se muestra reducida, así conserva
              // las proporciones.
              final ancho = math.min(1150.0, espacio.maxWidth / _escala);
              final alto = math.min(760.0, espacio.maxHeight / _escala);
              return Center(
                child: SizedBox(
                  width: ancho * _escala,
                  height: alto * _escala,
                  child: FittedBox(
                    child: SizedBox(
                      width: ancho,
                      height: alto,
                      child: _partida(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ],
  );

  Widget _partida() => Material(
    elevation: 8,
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(22),
    child: _enBlanco(
      Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: PanelMarca(alVolver: _salir)),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(36, 8, 36, 4),
                child: _formulario(),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  /// Teléfono: la marca y la ilustración arriba, el formulario abajo.
  Widget _angosto() => SafeArea(
    child: SingleChildScrollView(
      child: Column(
        children: [
          // En el teléfono basta la flecha: la marca ya se vio al entrar. La
          // mascota sube a su altura y el título va debajo.
          Stack(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      SizedBox(height: 150, child: IlustracionRepartidor()),
                      SizedBox(height: 4),
                      LemaRegistro(tamano: 19),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 8,
                top: 8,
                child: IconButton(
                  tooltip: 'Volver'.tr,
                  onPressed: _salir,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: SurcaFijos.crema,
                  ),
                ),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: _enBlanco(
              Centrado(
                ancho: 560,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: _formulario(),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ventana = MediaQuery.sizeOf(context);
    // Atrás retrocede un paso antes de salir del registro.
    return PopScope(
      canPop: _paso == 0,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _irA(_paso - 1);
      },
      child: Scaffold(
        backgroundColor: ColoresRegistro.verde,
        body: ventana.width >= 900 && ventana.height >= 560
            ? _amplio()
            : _angosto(),
      ),
    );
  }
}
