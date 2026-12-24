import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../l10n/traductor.dart';
import '../../legal/control_cookies.dart';
import 'ilustracion_cookies.dart';

/// Aviso de cookies de la web, como una tarjeta en la esquina. Sale en la vista
/// pública si no hay una elección, o cuando la persona pide cambiarla.
class BannerCookies extends StatefulWidget {
  const BannerCookies({super.key, required this.alVerPolitica});

  /// Abre la política de cookies y termina cuando la persona regresa.
  final Future<void> Function() alVerPolitica;

  @override
  State<BannerCookies> createState() => _BannerCookiesState();
}

class _BannerCookiesState extends State<BannerCookies> {
  bool _personalizar = false;
  bool _leyendoPolitica = false;
  late bool _preferencias = ControlCookies.instancia.preferencias;

  /// La tarjeta se quita mientras se lee la política, para no taparla.
  Future<void> _verPolitica() async {
    setState(() => _leyendoPolitica = true);
    await widget.alVerPolitica();
    if (mounted) setState(() => _leyendoPolitica = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_leyendoPolitica) return const SizedBox.shrink();
    // En la esquina y sin oscurecer: se puede seguir mirando sin elegir.
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, medidas) => Align(
            alignment: Alignment.bottomRight,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: _tarjeta(context, medidas.biggest),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjeta(BuildContext context, Size libre) {
    final altoLibre = libre.height;
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final control = ControlCookies.instancia;
    // En pantallas bajas o al personalizar, el dibujo deja el espacio.
    final conDibujo = altoLibre >= 560 && libre.width >= 600 && !_personalizar;
    // Si hay alto suficiente, los botones quedan fijos y solo se desplaza lo
    // de arriba; si no, se desplaza toda la tarjeta.
    final botonesFijos =
        altoLibre >= 480 && MediaQuery.textScalerOf(context).scale(10) <= 13;
    const forma = StadiumBorder();
    // Enlaces pequeños para que los dos quepan en una línea.
    final enlace = TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      textStyle: tema.bodySmall!.copyWith(fontWeight: FontWeight.w600),
    );
    const tamano = Size.fromHeight(48);

    final arriba = <Widget>[
      // Deja libre la esquina de la X.
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Center(child: _Etiqueta()),
      ),
      const SizedBox(height: 10),
      if (conDibujo) ...[
        IlustracionCookies(alto: (altoLibre - 460).clamp(90.0, 120.0)),
        const SizedBox(height: 10),
      ],
      Semantics(
        header: true,
        child: Text(
          textos.cookiesTitulo,
          textAlign: TextAlign.center,
          style: tema.titleLarge!.copyWith(
            fontFamily: 'NotoSerif',
            fontWeight: FontWeight.w700,
            color: colores.primary,
          ),
        ),
      ),
      // Al personalizar, cada interruptor ya se explica solo.
      if (!_personalizar) ...[
        const SizedBox(height: 8),
        Text(
          textos.cookiesTexto,
          textAlign: TextAlign.center,
          style: tema.bodySmall!.copyWith(height: 1.4),
        ),
      ],
      if (_personalizar) ...[
        const SizedBox(height: 8),
        SwitchListTile(
          value: true,
          onChanged: null,
          contentPadding: EdgeInsets.zero,
          title: Text(textos.cookiesNecesarias),
          subtitle: Text(textos.cookiesNecesariasDetalle),
        ),
        SwitchListTile(
          key: const Key('cookies_preferencias'),
          value: _preferencias,
          onChanged: (v) => setState(() => _preferencias = v),
          contentPadding: EdgeInsets.zero,
          title: Text(textos.cookiesPreferencias),
          subtitle: Text(textos.cookiesPreferenciasDetalle),
        ),
      ],
    ];
    final botones = <Widget>[
      const SizedBox(height: 16),
      FilledButton(
        key: const Key('cookies_aceptar'),
        style: FilledButton.styleFrom(shape: forma, minimumSize: tamano),
        onPressed: control.aceptarTodas,
        child: Text(textos.cookiesAceptarTodas),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        key: Key(_personalizar ? 'cookies_guardar' : 'cookies_necesarias'),
        style: OutlinedButton.styleFrom(shape: forma, minimumSize: tamano),
        onPressed: _personalizar
            ? () => control.guardar(preferencias: _preferencias)
            : control.soloNecesarias,
        child: Text(
          _personalizar ? textos.cookiesGuardar : textos.cookiesSoloNecesarias,
        ),
      ),
      const SizedBox(height: 4),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          if (!_personalizar)
            TextButton.icon(
              key: const Key('cookies_personalizar'),
              style: enlace,
              onPressed: () => setState(() => _personalizar = true),
              icon: const Icon(Icons.settings_outlined, size: 18),
              label: Text(textos.cookiesPersonalizar),
            ),
          TextButton.icon(
            style: enlace,
            onPressed: _verPolitica,
            icon: const Icon(Icons.description_outlined, size: 18),
            label: Text(textos.cookiesMasInformacion),
          ),
        ],
      ),
    ];
    const margen = EdgeInsets.fromLTRB(24, 18, 24, 12);
    Widget columna(List<Widget> hijos) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: hijos,
    );

    return Material(
      key: const Key('banner_cookies'),
      color: colores.surface,
      elevation: 12,
      shadowColor: Colors.black45,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (botonesFijos)
            Padding(
              padding: margen,
              child: columna([
                Flexible(child: SingleChildScrollView(child: columna(arriba))),
                ...botones,
              ]),
            )
          else
            SingleChildScrollView(
              padding: margen,
              child: columna([...arriba, ...botones]),
            ),
          Positioned(
            top: 6,
            right: 6,
            // Sin tooltip: el aviso está por encima del Navigator.
            child: Semantics(
              label: 'Cerrar'.tr,
              child: IconButton(
                key: const Key('cookies_cerrar'),
                onPressed: control.cerrar,
                icon: const Icon(Icons.close),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// La pastilla de arriba: "Cookies y almacenamiento".
class _Etiqueta extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: ShapeDecoration(
        color: colores.primary.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cookie_outlined, size: 16, color: colores.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Cookies y almacenamiento'.tr.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                fontWeight: FontWeight.w700,
                color: colores.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
