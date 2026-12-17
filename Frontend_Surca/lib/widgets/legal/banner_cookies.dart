import 'package:flutter/material.dart';

import '../../l10n/textos.dart';
import '../../legal/control_cookies.dart';

/// Aviso de cookies al pie de la web. Se muestra la primera vez, cuando vence
/// la elección o cuando la persona pide cambiarla.
class BannerCookies extends StatefulWidget {
  const BannerCookies({super.key, required this.alVerPolitica});

  /// Abre la política de cookies.
  final VoidCallback alVerPolitica;

  @override
  State<BannerCookies> createState() => _BannerCookiesState();
}

class _BannerCookiesState extends State<BannerCookies> {
  bool _personalizar = false;
  late bool _preferencias = ControlCookies.instancia.preferencias;

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final control = ControlCookies.instancia;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Material(
              key: const Key('banner_cookies'),
              color: colores.surface,
              elevation: 8,
              shadowColor: Colors.black45,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          textos.cookiesTitulo,
                          style: tema.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colores.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        textos.cookiesTexto,
                        style: tema.bodyMedium!.copyWith(height: 1.4),
                      ),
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
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton(
                            key: const Key('cookies_aceptar'),
                            onPressed: control.aceptarTodas,
                            child: Text(textos.cookiesAceptarTodas),
                          ),
                          if (_personalizar)
                            OutlinedButton(
                              key: const Key('cookies_guardar'),
                              onPressed: () =>
                                  control.guardar(preferencias: _preferencias),
                              child: Text(textos.cookiesGuardar),
                            )
                          else ...[
                            OutlinedButton(
                              key: const Key('cookies_necesarias'),
                              onPressed: control.soloNecesarias,
                              child: Text(textos.cookiesSoloNecesarias),
                            ),
                            TextButton(
                              key: const Key('cookies_personalizar'),
                              onPressed: () =>
                                  setState(() => _personalizar = true),
                              child: Text(textos.cookiesPersonalizar),
                            ),
                          ],
                          TextButton(
                            onPressed: widget.alVerPolitica,
                            child: Text(textos.cookiesMasInformacion),
                          ),
                        ],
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
