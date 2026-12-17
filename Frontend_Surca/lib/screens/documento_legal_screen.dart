import 'package:flutter/material.dart';

import '../l10n/textos.dart';
import '../legal/documentos.dart';
import '../widgets/ancho_maximo.dart';

/// Muestra uno de los documentos legales: términos, privacidad o cookies.
class DocumentoLegalScreen extends StatelessWidget {
  const DocumentoLegalScreen(this.tipo, {super.key});

  final TipoLegal tipo;

  /// Abre el documento encima de la pantalla actual.
  static Future<void> abrir(BuildContext context, TipoLegal tipo) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => DocumentoLegalScreen(tipo)),
      );

  /// Nombre del documento en el idioma de la persona.
  static String nombre(BuildContext context, TipoLegal tipo) {
    final textos = context.textos;
    return switch (tipo) {
      TipoLegal.terminos => textos.legalTerminos,
      TipoLegal.privacidad => textos.legalPrivacidad,
      TipoLegal.cookies => textos.legalCookies,
    };
  }

  static String _fecha(DateTime fecha, bool ingles) {
    const es = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    const en = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return ingles
        ? '${en[fecha.month - 1]} ${fecha.day}, ${fecha.year}'
        : '${fecha.day} de ${es[fecha.month - 1]} de ${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    final textos = context.textos;
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final ingles = Localizations.localeOf(context).languageCode == 'en';
    final documento = TextosLegales.de(tipo, ingles: ingles);
    return Scaffold(
      appBar: AppBar(title: Text(documento.titulo)),
      body: AnchoMaximo(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              Text(
                textos.legalVersion(
                  TextosLegales.version,
                  _fecha(TextosLegales.vigencia, ingles),
                ),
                style: tema.bodySmall!.copyWith(color: colores.secondary),
              ),
              const SizedBox(height: 12),
              // Aviso de que es un proyecto de prueba y un borrador.
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colores.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${textos.legalAvisoPrueba} ${textos.legalRevisionPendiente}',
                  style: tema.bodySmall!.copyWith(color: colores.onSurface),
                ),
              ),
              const SizedBox(height: 16),
              Text(documento.introduccion, style: tema.bodyLarge),
              for (final seccion in documento.secciones) ...[
                const SizedBox(height: 22),
                Semantics(
                  header: true,
                  child: Text(
                    seccion.titulo,
                    style: tema.titleMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colores.primary,
                    ),
                  ),
                ),
                for (final parrafo in seccion.parrafos) ...[
                  const SizedBox(height: 8),
                  Text(parrafo, style: tema.bodyMedium!.copyWith(height: 1.45)),
                ],
                if (seccion.filas.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _Filas(seccion.filas),
                ],
                for (final parrafo in seccion.cierre) ...[
                  const SizedBox(height: 10),
                  Text(parrafo, style: tema.bodyMedium!.copyWith(height: 1.45)),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Filas de dos datos, uno sobre otro, como "Pedidos / 2 años".
class _Filas extends StatelessWidget {
  const _Filas(this.filas);

  final List<(String, String)> filas;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colores.outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < filas.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colores.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      filas[i].$1,
                      style: tema.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colores.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      filas[i].$2,
                      style: tema.bodyMedium!.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
