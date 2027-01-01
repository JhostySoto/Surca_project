import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../tema/tema_app.dart';
import '../data/api_simulada.dart';
import '../data/claves.dart';
import '../data/fotos.dart';
import '../data/productos_ejemplo.dart';
import '../models/producto.dart';
import '../widgets/confirmar_salida.dart';
import '../widgets/formulario_cuenta.dart';
import '../widgets/icono_alimento.dart';
import '../widgets/imagen_producto.dart';
import '../widgets/ancho_maximo.dart';
import '../l10n/traductor.dart';

const unidadesDeVenta = [
  'libra',
  'kilo',
  'unidad',
  'atado',
  'cubeta',
  'litro',
  'quintal',
];

/// Convierte "1,50" o "1.50" a centavos. Devuelve null si no es un precio válido.
int? precioEnCentavos(String texto) {
  final limpio = texto.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,5}(\.\d{1,2})?$').hasMatch(limpio)) return null;
  return (double.parse(limpio) * 100).round();
}

/// Publica un producto en dos pasos: sus datos y luego precio y cantidad.
/// Al terminar devuelve el producto creado.
class PublicarProductoScreen extends StatefulWidget {
  const PublicarProductoScreen({
    super.key,
    this.api,
    this.elegirFoto = elegirFotoDelTelefono,
  });

  /// Permite usar una foto falsa en las pruebas.
  final ElegirFoto elegirFoto;

  /// Permite pasar otra API en las pruebas.
  final ApiSimulada? api;

  @override
  State<PublicarProductoScreen> createState() => _PublicarProductoScreenState();
}

class _PublicarProductoScreenState extends State<PublicarProductoScreen>
    with SingleTickerProviderStateMixin {
  late final ApiSimulada _api = widget.api ?? ApiSimulada();

  final _formularioDatos = GlobalKey<FormState>();
  final _formularioPrecio = GlobalKey<FormState>();

  /// Entrada del paso que se muestra.
  late final AnimationController _entrada = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  /// 0 son los datos y 1 es precio y cantidad.
  int _paso = 0;
  final _nombre = TextEditingController();
  final _precio = TextEditingController();
  final _cantidad = TextEditingController();
  final _descripcion = TextEditingController();
  Categoria? _categoria;
  String _unidad = unidadesDeVenta.first;
  String _imagen = '';

  /// La foto que la persona tomó o subió, si hay una.
  String? _fotoPropia;
  bool _enviando = false;

  /// Error del último intento. Se muestra sobre el botón para no taparlo.
  String? _error;

  /// La misma clave se reutiliza al reintentar, para no publicar dos veces.
  final String _clave = nuevaClave();

  @override
  void dispose() {
    _entrada.dispose();
    _nombre.dispose();
    _precio.dispose();
    _cantidad.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  /// Hay algo escrito o elegido que se perdería al salir.
  bool _hayCambios() =>
      _categoria != null ||
      _imagen.isNotEmpty ||
      _fotoPropia != null ||
      _unidad != unidadesDeVenta.first ||
      [
        _nombre,
        _precio,
        _cantidad,
        _descripcion,
      ].any((campo) => campo.text.trim().isNotEmpty);

  void _irAlPaso(int paso) {
    FocusScope.of(context).unfocus();
    setState(() {
      _paso = paso;
      _error = null;
    });
    if (!MediaQuery.disableAnimationsOf(context)) _entrada.forward(from: 0);
  }

  void _continuar() {
    if (_formularioDatos.currentState!.validate()) _irAlPaso(1);
  }

  Future<void> _publicar() async {
    if (_enviando || !_formularioPrecio.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _enviando = true;
      _error = null;
    });
    try {
      final producto = await _api.publicarProducto(
        nombre: _nombre.text,
        categoria: _categoria!,
        precioCentavos: precioEnCentavos(_precio.text)!,
        unidad: _unidad,
        cantidad: int.parse(_cantidad.text),
        descripcion: _descripcion.text,
        imagen: _imagen,
        claveIdempotencia: _clave,
      );
      if (!mounted) return;
      Navigator.of(context).pop(producto);
    } on ApiException catch (e) {
      // Lo escrito se conserva para volver a intentar.
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _error = e.mensaje;
      });
    }
  }

  /// Pregunta de dónde sacar la foto y la deja elegida.
  Future<void> _tomarFoto() async {
    FocusScope.of(context).unfocus();
    final origen = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (origen, icono, texto) in [
              (
                ImageSource.camera,
                Icons.photo_camera_rounded,
                'Tomar una foto'.tr,
              ),
              (
                ImageSource.gallery,
                Icons.photo_library_rounded,
                'Subir desde mis fotos'.tr,
              ),
            ])
              ListTile(
                leading: Icon(
                  icono,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(texto, style: const TextStyle(fontSize: 18)),
                onTap: () => Navigator.of(context).pop(origen),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (origen == null || !mounted) return;
    try {
      final bytes = await widget.elegirFoto(origen);
      if (bytes == null || !mounted) return;
      setState(() => _imagen = _fotoPropia = fotoComoTexto(bytes));
    } on FotoNoAdmitida catch (e) {
      if (mounted) mostrarError(context, e.mensaje);
    } on PlatformException {
      // Pasa si no se dio permiso o el equipo no tiene cámara.
      if (!mounted) return;
      mostrarError(
        context,
        'No pudimos abrir la cámara o tus fotos. Revisa los permisos.'.tr,
      );
    }
  }

  /// Abre la foto en grande para verla bien. Desde ahí se puede dejar elegida
  /// o eliminar si no gustó.
  Future<void> _verFotoPropia() async {
    final propia = _fotoPropia;
    if (propia == null) return;
    FocusScope.of(context).unfocus();
    final eliminar = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogo) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Cerrar'.tr,
                  color: Colors.white,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(dialogo).pop(false),
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  maxScale: 4,
                  child: Center(
                    child: Image(
                      image: imagenDeProducto(propia),
                      fit: BoxFit.contain,
                      semanticLabel: 'Tu foto en grande'.tr,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('eliminar_foto'),
                        onPressed: () => Navigator.of(dialogo).pop(true),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text('Eliminar'.tr),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.of(dialogo).pop(false),
                        icon: const Icon(Icons.check_rounded),
                        label: Text('Usar esta foto'.tr),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (eliminar == true) {
      _quitarFotoPropia();
    } else {
      setState(() => _imagen = propia);
    }
  }

  void _quitarFotoPropia() {
    setState(() {
      if (_imagen == _fotoPropia) _imagen = '';
      _fotoPropia = null;
    });
  }

  /// Primero el botón para una foto propia y luego las que vienen en la app.
  /// Tocar la foto elegida la deja sin elegir.
  Widget _selectorDeFoto() {
    final propia = _fotoPropia;
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _BotonFoto(key: const Key('tomar_foto'), alPulsar: _tomarFoto),
          if (propia != null)
            Stack(
              children: [
                _foto(
                  const Key('foto_propia'),
                  propia,
                  'Tu foto'.tr,
                  alTocar: _verFotoPropia,
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton.filled(
                    tooltip: 'Quitar tu foto'.tr,
                    onPressed: _quitarFotoPropia,
                    iconSize: 16,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: ColoresMarca.fondoBotonFoto,
                      foregroundColor: ColoresMarca.blanco,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ),
              ],
            ),
          for (var i = 0; i < productosEjemplo.length; i++)
            _foto(
              Key('foto_${i + 1}'),
              productosEjemplo[i].imagen,
              'Foto de {0}'.trCon([productosEjemplo[i].nombre]),
            ),
        ],
      ),
    );
  }

  Widget _foto(Key clave, String ruta, String nombre, {VoidCallback? alTocar}) {
    final elegida = ruta == _imagen;
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Semantics(
        button: true,
        selected: elegida,
        label: nombre,
        child: InkWell(
          key: clave,
          borderRadius: BorderRadius.circular(18),
          onTap: alTocar ?? () => setState(() => _imagen = elegida ? '' : ruta),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                width: 3,
                color: elegida
                    ? Theme.of(context).colorScheme.primary
                    : ColoresMarca.transparente,
              ),
            ),
            child: ImagenProducto(
              ruta: ruta,
              nombre: nombre,
              ancho: 78,
              alto: 78,
            ),
          ),
        ),
      ),
    );
  }

  /// Cuadros grandes con el símbolo de cada categoría.
  Widget _selectorDeCategoria() {
    return FormField<Categoria>(
      validator: (_) => _categoria == null ? 'Elige una categoría'.tr : null,
      builder: (campo) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in Categoria.ofrecidas)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: _Opcion(
                      key: Key('categoria_${c.name}'),
                      elegida: _categoria == c,
                      alElegir: () {
                        setState(() => _categoria = c);
                        campo.didChange(c);
                      },
                      ancho: 96,
                      relleno: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          IconoAlimento(
                            iconoCategoria(c),
                            color: Theme.of(context).colorScheme.primary,
                            tamano: 40,
                          ),
                          const SizedBox(height: 4),
                          // Mismo tamaño de letra en todas; los nombres
                          // largos pasan a una segunda línea.
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 32),
                            child: Text(
                              c == Categoria.cereales
                                  ? 'Cereales'.tr
                                  : c.etiqueta,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (campo.hasError) ...[
            const SizedBox(height: 6),
            Text(
              campo.errorText!,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 13,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _titulo(String texto) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      texto,
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontSize: 17,
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
  );

  Widget _pasoDatos() {
    const espacio = SizedBox(height: 20);
    return Form(
      key: _formularioDatos,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _titulo('Elige una foto de tu producto (opcional)'.tr),
          _selectorDeFoto(),
          espacio,
          TextFormField(
            key: const Key('campo_producto'),
            controller: _nombre,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 120,
            validator: (v) => (v?.trim() ?? '').isEmpty
                ? 'Escribe el nombre del producto'.tr
                : null,
            decoration: decoracionCampo(
              context,
              'Nombre del producto'.tr,
            ).copyWith(counterText: ''),
          ),
          espacio,
          _titulo('Categoría'.tr),
          _selectorDeCategoria(),
          const SizedBox(height: 28),
          _BotonPaso(
            key: const Key('boton_continuar'),
            texto: 'Continuar'.tr,
            icono: Icons.chevron_right_rounded,
            alPulsar: _continuar,
          ),
        ],
      ),
    );
  }

  Widget _pasoPrecio() {
    const espacio = SizedBox(height: 18);
    return Form(
      key: _formularioPrecio,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            key: const Key('campo_precio'),
            controller: _precio,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            validator: (v) {
              final centavos = precioEnCentavos(v ?? '');
              return centavos == null || centavos <= 0
                  ? 'Precio mayor que 0'.tr
                  : null;
            },
            decoration: decoracionCampo(context, 'Precio \$'.tr),
          ),
          espacio,
          _titulo('Por cada'.tr),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final u in unidadesDeVenta)
                _Opcion(
                  key: Key('unidad_$u'),
                  elegida: _unidad == u,
                  alElegir: () => setState(() => _unidad = u),
                  child: Text(
                    '${u.tr[0].toUpperCase()}${u.tr.substring(1)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
            ],
          ),
          espacio,
          TextFormField(
            key: const Key('campo_cantidad'),
            controller: _cantidad,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 6,
            validator: (v) => int.tryParse(v ?? '') == null
                ? 'Escribe la cantidad. Pon 0 si está agotado'.tr
                : null,
            decoration: decoracionCampo(
              context,
              'Cantidad disponible'.tr,
            ).copyWith(counterText: ''),
          ),
          espacio,
          TextFormField(
            controller: _descripcion,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 4,
            maxLength: 300,
            decoration: decoracionCampo(
              context,
              'Descripción (opcional)'.tr,
            ).copyWith(alignLabelWithHint: true),
          ),
          const SizedBox(height: 16),
          if (_error != null) ...[
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 17,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_enviando)
            const SizedBox(
              height: 60,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            _BotonPaso(
              key: const Key('boton_publicar'),
              texto: 'Publicar producto'.tr,
              icono: Icons.check_rounded,
              alPulsar: _publicar,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avance = CurvedAnimation(
      parent: _entrada,
      curve: Curves.easeOutCubic,
    );
    return ConfirmarSalida(
      escuchar: [_nombre, _precio, _cantidad, _descripcion],
      hayCambios: _hayCambios,
      ocupado: _enviando,
      // Desde el segundo paso, volver regresa al primero.
      alRetroceder: _paso == 0 ? null : () => _irAlPaso(0),
      child: Scaffold(
        appBar: AppBar(title: Text('Publicar producto'.tr)),
        body: Centrado(
          ancho: 640,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(end: (_paso + 1) / 2),
                              duration: const Duration(milliseconds: 450),
                              curve: Curves.easeInOutCubic,
                              builder: (context, valor, _) =>
                                  LinearProgressIndicator(
                                    value: valor,
                                    minHeight: 9,
                                    borderRadius: BorderRadius.circular(5),
                                    backgroundColor: Theme.of(context)
                                        .colorScheme
                                        .outlineVariant,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Paso {0} de 2'.trCon([_paso + 1]),
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _paso == 0
                            ? 'Paso 1: Datos del producto'.tr
                            : 'Paso 2: Precio y cantidad'.tr,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    // Cada paso empieza arriba.
                    key: ValueKey('scroll_$_paso'),
                    padding: const EdgeInsets.all(24),
                    child: FadeTransition(
                      opacity: avance,
                      child: SlideTransition(
                        position: avance.drive(
                          Tween(
                            begin: Offset(_paso == 0 ? -0.15 : 0.15, 0),
                            end: Offset.zero,
                          ),
                        ),
                        // Los dos pasos siguen vivos para no borrar lo escrito.
                        child: Column(
                          children: [
                            Offstage(offstage: _paso != 0, child: _pasoDatos()),
                            Offstage(
                              offstage: _paso != 1,
                              child: _pasoPrecio(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón con borde punteado para tomar o subir una foto.
class _BotonFoto extends StatelessWidget {
  const _BotonFoto({super.key, required this.alPulsar});

  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    final borde = BorderRadius.circular(14);
    return Center(
      child: CustomPaint(
        foregroundPainter: _BordePunteado(
          Theme.of(context).colorScheme.primary,
        ),
        child: Material(
          color: Theme.of(context).colorScheme.primaryContainer
              .withValues(alpha: 0.3),
          borderRadius: borde,
          child: InkWell(
            borderRadius: borde,
            onTap: alPulsar,
            child: SizedBox(
              width: 90,
              height: 86,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Icon(
                        Icons.photo_camera_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 30,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tomar o\nsubir foto'.tr,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 13,
                          height: 1.2,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BordePunteado extends CustomPainter {
  const _BordePunteado(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final borde = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
      );
    final trazo = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final parte in borde.computeMetrics()) {
      for (var d = 0.0; d < parte.length; d += 10) {
        canvas.drawPath(parte.extractPath(d, d + 5), trazo);
      }
    }
  }

  // Va encima del fondo para que los trazos se vean completos.
  @override
  bool shouldRepaint(_BordePunteado anterior) => anterior.color != color;
}

/// Opción que se puede tocar y queda resaltada en verde.
class _Opcion extends StatelessWidget {
  const _Opcion({
    super.key,
    required this.elegida,
    required this.alElegir,
    required this.child,
    this.ancho,
    this.relleno = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  final bool elegida;
  final VoidCallback alElegir;
  final Widget child;
  final double? ancho;
  final EdgeInsets relleno;

  @override
  Widget build(BuildContext context) {
    final borde = BorderRadius.circular(18);
    return Semantics(
      button: true,
      selected: elegida,
      child: Material(
        color: elegida
            ? Theme.of(context).colorScheme.primaryContainer
                  .withValues(alpha: 0.4)
            : Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: borde,
          side: BorderSide(
            color: elegida
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
            width: elegida ? 2.5 : 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: borde,
          onTap: alElegir,
          child: Container(width: ancho, padding: relleno, child: child),
        ),
      ),
    );
  }
}

/// Botón ancho con un ícono a la derecha.
class _BotonPaso extends StatelessWidget {
  const _BotonPaso({
    super.key,
    required this.texto,
    required this.icono,
    required this.alPulsar,
  });

  final String texto;
  final IconData icono;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: FilledButton(
        onPressed: alPulsar,
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                texto,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(icono),
          ],
        ),
      ),
    );
  }
}
