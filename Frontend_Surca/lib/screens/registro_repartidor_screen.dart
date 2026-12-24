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
import '../widgets/formulario_cuenta.dart';
import '../widgets/repartidor/barra_registro.dart';
import '../widgets/repartidor/fondo_registro.dart';
import '../widgets/repartidor/linea_de_tiempo.dart';
import '../widgets/repartidor/tarjeta_opcion.dart';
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

/// Parroquias urbanas de Loja.
const _sectores = [
  'El Sagrario',
  'San Sebastián',
  'Sucre',
  'El Valle',
  'Carigán',
  'Punzara',
];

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

class _RegistroRepartidorScreenState extends State<RegistroRepartidorScreen> {
  static List<(String, IconData)> get _pasos => [
    ('Tus datos'.tr, Icons.person_outline_rounded),
    ('Tu vehículo'.tr, Icons.two_wheeler_rounded),
    ('Horario'.tr, Icons.schedule_rounded),
  ];
  static List<String> get _frases => [
    'Lleva los pedidos del campo a las casas de Loja.'.tr,
    'Detalles de tu vehículo y zona de reparto en Loja.'.tr,
    'Elige tu disponibilidad para entregar pedidos frescos.'.tr,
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
  String? _sector;
  int _paso = 0;
  Vehiculo _vehiculo = Vehiculo.moto;
  bool _licencia = false;
  bool _aceptaTerminos = false;
  bool _aceptaPrivacidad = false;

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
    super.dispose();
  }

  void _irA(int paso) {
    FocusScope.of(context).unfocus();
    quitarAviso();
    setState(() => _paso = paso);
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
    if (!_formularios[_paso].currentState!.validate()) {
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
    mostrarAvisoFlotante(context, 'Registro de repartidor listo (simulado)'.tr);
    // Sin flecha para regresar: ya quedó dentro de la vista del repartidor.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => RepartidorScreen(nombre: nombre)),
      (_) => false,
    );
  }

  /// Crea la cuenta de repartidor y guarda sus datos. La cédula no se guarda.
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
          sector: _sector ?? '',
          vehiculo: _vehiculo.guardado,
          cilindraje: '',
          placa: _vehiculo.conMotor ? _placa.text.trim() : '',
        ),
        licencia: _vehiculo.conMotor && _licencia,
        turnos: [for (final turno in _turnos) turno.name],
      );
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
                        'volver a un paso hecho tocándolo en la línea de tiempo. '
                        'Tu cédula no se guarda.'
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
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: ancho),
      );

  InputDecoration _decoracion(IconData icono, String ejemplo) {
    final error = Theme.of(context).colorScheme.error;
    return InputDecoration(
      hintText: ejemplo,
      hintStyle: TextStyle(color: SurcaFijos.marron.withValues(alpha: .55)),
      prefixIcon: Icon(icono, color: SurcaFijos.verdeOscuro),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 11),
      border: _borde(TarjetaOpcion.borde),
      enabledBorder: _borde(TarjetaOpcion.borde),
      focusedBorder: _borde(SurcaFijos.verdeOscuro, 2),
      errorBorder: _borde(error),
      focusedErrorBorder: _borde(error, 2),
    );
  }

  /// El nombre del campo arriba y la caja debajo.
  Widget _rotulado(String rotulo, Widget campo) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        rotulo,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF2B2B24),
        ),
      ),
      const SizedBox(height: 6),
      campo,
    ],
  );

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
  }) => _rotulado(
    rotulo,
    TextFormField(
      key: Key(clave),
      controller: controlador,
      keyboardType: teclado,
      inputFormatters: filtros,
      textCapitalization: mayusculas,
      textInputAction: TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validar,
      decoration: _decoracion(icono, ejemplo),
    ),
  );

  /// Dos campos lado a lado; en pantalla angosta, uno debajo del otro.
  Widget _pareja(bool ancho, Widget uno, Widget dos) => ancho
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: uno),
            const SizedBox(width: 12),
            Expanded(child: dos),
          ],
        )
      : Column(children: [uno, const SizedBox(height: 10), dos]);

  Widget _casilla(String texto, bool valor, ValueChanged<bool> alCambiar) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: valor,
            activeColor: SurcaFijos.verdeOscuro,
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
        _campo(
          'repartidor_nombre',
          'Nombre y apellido'.tr,
          Icons.person_outline_rounded,
          'Tu nombre y apellido'.tr,
          _nombre,
          mayusculas: TextCapitalization.words,
          filtros: [
            FilteringTextInputFormatter.allow(
              RegExp(r"[a-zA-ZáéíóúüñÁÉÍÓÚÜÑ' -]"),
            ),
            LengthLimitingTextInputFormatter(60),
          ],
          validar: controlarNombre,
        ),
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
      const SizedBox(height: 10),
      _pareja(
        ancho,
        _campo(
          'repartidor_correo',
          'Correo electrónico'.tr,
          Icons.mail_outline_rounded,
          'nombre@ejemplo.com',
          _correo,
          teclado: TextInputType.emailAddress,
          validar: (v) => validarCorreo(context, v),
        ),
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
      if (_conServidor) ...[
        const SizedBox(height: 10),
        CampoContrasena(
          key: const Key('repartidor_contrasena'),
          controlador: _contrasena,
          ayuda: context.textos.accesoMinimoCaracteres,
          validar: (v) => (v ?? '').length < 8
              ? context.textos.accesoContrasenaCorta
              : null,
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
        Icon(v.icono, size: 26, color: SurcaFijos.verdeOscuro),
        const SizedBox(height: 2),
        Text(
          v.etiqueta,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        Text(
          v.nota,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: SurcaFijos.marron),
        ),
      ],
    ),
  );

  Widget _transporte(bool ancho) {
    final sector = _rotulado(
      'Sector donde repartes (Loja)'.tr,
      DropdownButtonFormField<String>(
        key: const Key('repartidor_sector'),
        initialValue: _sector,
        isExpanded: true,
        hint: Text('Elige tu sector'.tr),
        decoration: _decoracion(Icons.place_outlined, ''),
        items: [
          for (final sector in _sectores)
            DropdownMenuItem(value: sector, child: Text(sector)),
        ],
        onChanged: (v) => _sector = v,
        validator: (v) => v == null ? 'Elige tu sector'.tr : null,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final v in Vehiculo.values) ...[
                if (v != Vehiculo.values.first) const SizedBox(width: 10),
                Expanded(child: _tarjetaVehiculo(v)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (_vehiculo.conMotor) ...[
          _pareja(
            ancho,
            _campo(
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
            ),
            sector,
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: _casilla(
              'Tengo licencia de conducir vigente'.tr,
              _licencia,
              (v) => _licencia = v,
            ),
          ),
        ] else
          sector,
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
          Icon(turno.icono, size: 28, color: SurcaFijos.marron),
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
                    color: SurcaFijos.marron,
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
            color: elegido ? SurcaFijos.verdeOscuro : TarjetaOpcion.borde,
          ),
        ],
      ),
    );
  }

  Widget _horario(bool ancho) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final turno in Turno.values) ...[
        if (!ancho && turno != Turno.values.first) const SizedBox(height: 8),
        if (!ancho) _tarjetaTurno(turno),
      ],
      if (ancho)
        Row(
          children: [
            for (final turno in Turno.values) ...[
              if (turno != Turno.values.first) const SizedBox(width: 10),
              Expanded(child: _tarjetaTurno(turno)),
            ],
          ],
        ),
      const Divider(height: 20),
      _casillaLegal(
        const Key('repartidor_acepta'),
        TipoLegal.terminos,
        _aceptaTerminos,
        (v) => setState(() => _aceptaTerminos = v),
      ),
      _casillaLegal(
        const Key('repartidor_acepta_privacidad'),
        TipoLegal.privacidad,
        _aceptaPrivacidad,
        (v) => setState(() => _aceptaPrivacidad = v),
      ),
      Text(
        'Más adelante podrás cambiar tus horarios desde tu perfil.'.tr,
        style: const TextStyle(fontSize: 12, color: SurcaFijos.marron),
      ),
    ],
  );

  Widget _casillaLegal(
    Key clave,
    TipoLegal tipo,
    bool valor,
    ValueChanged<bool> alCambiar,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Checkbox(
          key: clave,
          value: valor,
          activeColor: SurcaFijos.verdeOscuro,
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
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    return Row(
      children: [
        if (_paso > 0) ...[
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _irA(_paso - 1),
              style: OutlinedButton.styleFrom(
                foregroundColor: SurcaFijos.verdeOscuro,
                side: const BorderSide(color: SurcaFijos.verdeOscuro),
                shape: forma,
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              label: Text('Atrás'.tr),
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
                backgroundColor: SurcaFijos.verdeOscuro,
                foregroundColor: SurcaFijos.crema,
                shape: forma,
                elevation: 3,
              ),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                ultimo ? Icons.check_rounded : Icons.arrow_forward_rounded,
                size: 20,
              ),
              label: Text(
                ultimo ? 'Registrarme'.tr : 'Continuar'.tr,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// La tarjeta blanca con el paso que toca.
  Widget _tarjeta() {
    final (titulo, detalle) = switch (_paso) {
      0 => (
        'Información personal'.tr,
        'Completa tus datos para registrarte como repartidor.'.tr,
      ),
      1 => ('Selecciona tu tipo de vehículo'.tr, null),
      _ => (
        '¿Cuándo puedes repartir?'.tr,
        'Elige los turnos en los que puedes entregar en Loja.'.tr,
      ),
    };
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: SurcaFijos.marron.withValues(alpha: .25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: TarjetaOpcion.borde),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        child: LayoutBuilder(
          builder: (context, espacio) {
            final ancho = espacio.maxWidth >= 500;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: SurcaFijos.verdeOscuro,
                  ),
                ),
                if (detalle != null)
                  Text(
                    detalle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: SurcaFijos.marron,
                    ),
                  ),
                const SizedBox(height: 10),
                Form(
                  key: _formularios[_paso],
                  child: switch (_paso) {
                    0 => _datos(ancho),
                    1 => _transporte(ancho),
                    _ => _horario(ancho),
                  },
                ),
                const SizedBox(height: 12),
                _botones(),
                const SizedBox(height: 6),
                Text(
                  'Paso {0} de {1} · Versión de prueba: tus datos no se guardan.'
                      .trCon([_paso + 1, _pasos.length]),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: SurcaFijos.marron,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Atrás retrocede un paso antes de salir del registro.
    return PopScope(
      canPop: _paso == 0,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _irA(_paso - 1);
      },
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: FondoRegistro()),
            SafeArea(
              child: Column(
                children: [
                  BarraRegistro(alVolver: _salir, alAyuda: _ayuda),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: Centrado(
                        ancho: 640,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Reparte con Surca'.tr,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'NotoSerif',
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: SurcaFijos.verdeOscuro,
                              ),
                            ),
                            Text(
                              _frases[_paso],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                color: SurcaFijos.marron,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 520,
                                ),
                                child: LineaDeTiempo(
                                  pasos: _pasos,
                                  actual: _paso,
                                  alVolver: _irA,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            _tarjeta(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
