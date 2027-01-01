import 'package:flutter/material.dart';

import '../../data/servicio_cuentas.dart';
import '../../l10n/traductor.dart';
import '../../theme/control_tema.dart';
import '../bandera_idioma.dart';
import '../boton_salir.dart';
import '../logo_en_circulo.dart';
import 'datos_admin.dart';
import 'piezas_admin.dart';

typedef SeccionAdmin = ({
  String titulo,
  String detalle,
  IconData icono,

  /// Cuántos hay, o null si todavía no se sabe o no aplica.
  int? cuantos,

  /// Segunda línea del menú, por ejemplo "3 por atender".
  String? nota,
});

/// Menú a la izquierda. En la computadora lleva nombres y contadores;
/// [compacto] deja solo los íconos (tableta o teléfono acostado).
class MenuAdmin extends StatelessWidget {
  const MenuAdmin({
    super.key,
    required this.secciones,
    required this.actual,
    required this.alElegir,
    required this.compacto,
  });

  final List<SeccionAdmin> secciones;
  final int actual;
  final ValueChanged<int> alElegir;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      width: compacto ? 68 : 232,
      decoration: BoxDecoration(
        color: colores.surfaceContainerLow,
        border: Border(right: BorderSide(color: colores.outlineVariant)),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!compacto) _marca(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(10),
                children: [
                  for (final (i, s) in secciones.indexed) _boton(context, i, s),
                ],
              ),
            ),
            if (!compacto) ...[
              Divider(height: 1, color: colores.outlineVariant),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Surca · Loja', style: letraTenue(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _marca(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colores.outlineVariant)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const LogoEnCirculo(diametro: 46),
              const SizedBox(width: 10),
              Text('Surca', style: letraTitulo(context, 24)),
            ],
          ),
          const SizedBox(height: 4),
          Pastilla(
            'Panel de control · Admin'.tr,
            fondo: colores.primaryContainer.withValues(alpha: 0.4),
            letra: colores.primary,
          ),
        ],
      ),
    );
  }

  Widget _boton(BuildContext context, int i, SeccionAdmin s) {
    final colores = Theme.of(context).colorScheme;
    final elegido = i == actual;
    final tinta = elegido ? colores.primary : colores.onSurface;
    final boton = Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        selected: elegido,
        button: true,
        child: Material(
          color: elegido
              ? colores.primaryContainer.withValues(alpha: 0.4)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            key: Key('menu_admin_$i'),
            borderRadius: BorderRadius.circular(10),
            onTap: () => alElegir(i),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 46),
              child: compacto
                  ? Icon(s.icono, color: tinta, semanticLabel: s.titulo)
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Row(
                        children: [
                          Icon(s.icono, size: 20, color: tinta),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.titulo,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: tinta,
                                  ),
                                ),
                                if (s.nota != null)
                                  Text(s.nota!, style: letraTenue(context, 11)),
                              ],
                            ),
                          ),
                          if (s.cuantos != null)
                            Pastilla(
                              '${s.cuantos}',
                              fondo: elegido
                                  ? colores.primaryContainer
                                  : colores.surface,
                              letra: elegido
                                  ? colores.onPrimaryContainer
                                  : colores.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    return compacto ? Tooltip(message: s.titulo, child: boton) : boton;
  }
}

/// Campana: cuántas notificaciones hay (fotos por revisar y pedidos sin
/// respuesta). Al pulsarla se abre la lista.
class CampanaAdmin extends StatelessWidget {
  const CampanaAdmin({
    super.key,
    required this.cuantas,
    required this.alPulsar,
  });

  final int cuantas;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('campana_admin'),
    tooltip: 'Notificaciones'.tr,
    onPressed: alPulsar,
    icon: Badge(
      isLabelVisible: cuantas > 0,
      label: Text('$cuantas'),
      child: const Icon(Icons.notifications_none_rounded),
    ),
  );
}

/// Círculo con las iniciales. Al tocarlo se abre la cuenta: modo oscuro,
/// idioma y salida.
class PerfilAdmin extends StatelessWidget {
  const PerfilAdmin({super.key});

  static String _iniciales(String nombre) {
    final partes = nombre.split(' ').where((p) => p.length > 2).toList();
    if (partes.isEmpty) return 'AD';
    return partes.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Widget _circulo(BuildContext context, String iniciales) => CircleAvatar(
    radius: 18,
    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
    child: Text(
      iniciales,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final usuario = ServicioCuentas.instancia.usuarioActual;
    final nombre = usuario?.nombre ?? 'Sin sesión'.tr;
    final iniciales = _iniciales(nombre);
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final ingles = ControlIdioma.instancia.esIngles;

    Widget opcion(String texto, Widget icono, VoidCallback alPulsar, Color c) =>
        TextButton.icon(
          onPressed: alPulsar,
          style: TextButton.styleFrom(
            foregroundColor: c,
            alignment: Alignment.centerLeft,
            minimumSize: const Size.fromHeight(44),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          icon: icono,
          label: Text(
            texto,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        );

    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colores.surfaceContainerLow),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(14)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colores.outlineVariant),
          ),
        ),
      ),
      menuChildren: [
        SizedBox(
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Administrador de Surca'.tr,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colores.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _circulo(context, iniciales),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colores.primary,
                          ),
                        ),
                        if (usuario != null && usuario.correo.isNotEmpty)
                          Text(
                            usuario.correo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: letraTenue(context),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              Divider(height: 20, color: colores.outlineVariant),
              opcion(
                oscuro ? 'Modo claro'.tr : 'Modo oscuro'.tr,
                Icon(
                  oscuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 19,
                ),
                () => ControlTema.instancia.value = oscuro
                    ? ThemeMode.light
                    : ThemeMode.dark,
                colores.onSurface,
              ),
              opcion(
                ingles ? 'Español' : 'English',
                BanderaIdioma(ingles: !ingles, ancho: 19),
                ControlIdioma.instancia.alternar,
                colores.onSurface,
              ),
              opcion(
                'Cerrar sesión'.tr,
                const Icon(Icons.logout_rounded, size: 19),
                () => salirDeLaCuenta(context),
                rojoAdmin(context),
              ),
            ],
          ),
        ),
      ],
      builder: (context, control, _) => IconButton(
        key: const Key('perfil_admin'),
        tooltip: 'Perfil'.tr,
        onPressed: () => control.isOpen ? control.close() : control.open(),
        icon: _circulo(context, iniciales),
      ),
    );
  }
}
