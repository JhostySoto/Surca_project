import 'package:flutter/material.dart';

import '../../data/carrito.dart';
import '../../data/entrega_ejemplo.dart';
import '../../data/servicio_cuentas.dart';
import '../../theme/control_tema.dart';
import '../../l10n/traductor.dart';
import '../admin/datos_admin.dart';
import '../bandera_idioma.dart';
import '../boton_salir.dart';
import 'colores_reparto.dart';
import 'fichas_entrega.dart';
import 'historial_repartidor.dart';
import 'logo_whatsapp.dart';
import 'mapa_real.dart';
import 'pedidos_disponibles.dart';
import 'perfil_repartidor.dart';

/// Vista del repartidor para computadora: menú a la izquierda y el contenido de
/// la sección elegida. El reparto todavía no está en la API, así que todo lo
/// que se muestra es simulado.
class PanelRepartidorAmplio extends StatelessWidget {
  const PanelRepartidorAmplio({
    super.key,
    required this.entrega,
    required this.nombre,
    required this.calificacion,
    required this.pestana,
    required this.entregado,
    required this.alElegir,
    required this.alConfirmar,
    required this.alContactar,
    required this.alReportar,
    required this.disponibles,
    required this.hoy,
    required this.alTomar,
    required this.alDescartar,
    required this.alRestaurar,
    required this.enLinea,
    required this.alCambiarLinea,
    this.canton,
    this.conVolver = true,
    this.real = false,
  });

  /// Con pedidos de la base no se muestra nada de ejemplo.
  final bool real;

  final bool enLinea;
  final ValueChanged<bool> alCambiarLinea;

  /// Quien entró con su cuenta no lleva flecha de regreso.
  final bool conVolver;

  /// La que se tomó; sin ninguna todavía es null.
  final EntregaSimulada? entrega;
  final String nombre;
  final String calificacion;
  final int pestana;
  final bool entregado;
  final ValueChanged<int> alElegir;
  final VoidCallback alConfirmar;
  final VoidCallback alContactar;
  final VoidCallback alReportar;

  final List<EntregaSimulada> disponibles;
  final String? canton;

  /// Las entregas terminadas hoy.
  final List<EntregaHecha> hoy;
  final ValueChanged<EntregaSimulada> alTomar;
  final ValueChanged<EntregaSimulada> alDescartar;
  final VoidCallback alRestaurar;

  bool get _ocupado => entrega != null && !entregado;

  int get _ganadoHoy => hoy.fold(0, (suma, e) => suma + e.envioCentavos);

  /// Pedidos (0), Ganancias (2) o Historial (3), también para el teléfono.
  Widget seccion(BuildContext context, {bool angosto = false}) =>
      switch (pestana) {
        0 => PedidosDisponibles(
          pedidos: disponibles,
          canton: canton,
          activo: enLinea,
          ocupado: _ocupado,
          alTomar: alTomar,
          alDescartar: alDescartar,
          alRestaurar: alRestaurar,
          conTitulo: angosto,
        ),
        2 => _ganancias(context, angosto: angosto),
        _ => HistorialRepartidor(hoy: hoy, real: real),
      };

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 250, child: _menu(context)),
        const VerticalDivider(width: 1),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _encabezado(context),
              const Divider(height: 1),
              Expanded(
                child: pestana == 1 && entrega != null
                    // La entrega llena la ventana; si es muy baja, se baja.
                    ? LayoutBuilder(
                        builder: (context, espacio) => SingleChildScrollView(
                          child: SizedBox(
                            height: espacio.maxHeight < 560
                                ? 560
                                : espacio.maxHeight,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: _entregas(context),
                            ),
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        key: ValueKey(pestana),
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1100),
                            child: pestana == 1
                                ? SinEntrega(alVerPedidos: () => alElegir(0))
                                : seccion(context),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menu(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    Widget opcion(int i, IconData icono, String texto, String? dato) {
      final elegida = pestana == i;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Material(
          color: elegida ? colores.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: ListTile(
            selected: elegida,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            leading: Icon(icono),
            title: Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: dato == null
                ? null
                : i < 2
                ? Badge(
                    label: Text(dato),
                    backgroundColor: tonoRojo(context).letra,
                    textColor: tonoRojo(context).fondo,
                  )
                : Text(dato, style: tema.bodySmall),
            onTap: () => alElegir(i),
          ),
        ),
      );
    }

    return Material(
      color: colores.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 16),
              child: Text(
                'Surca Repartidor'.tr,
                style: tema.titleLarge!.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
            ),
            opcion(
              0,
              Icons.list_alt_rounded,
              'Pedidos'.tr,
              !enLinea || disponibles.isEmpty ? null : '${disponibles.length}',
            ),
            opcion(
              1,
              Icons.local_shipping_outlined,
              'En ruta'.tr,
              _ocupado ? '1' : null,
            ),
            opcion(
              2,
              Icons.bar_chart_rounded,
              'Ganancias'.tr,
              dinero(_ganadoHoy),
            ),
            opcion(3, Icons.history_rounded, 'Historial'.tr, '${hoy.length}'),
          ],
        ),
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    final titulo = switch (pestana) {
      0 => 'Pedidos disponibles'.tr,
      1 =>
        entrega == null
            ? 'Entregas'.tr
            : entregado
            ? 'Entrega completada'.tr
            : 'Entrega en progreso'.tr,
      2 => 'Ganancias'.tr,
      _ => 'Historial'.tr,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 24, 14),
      child: Row(
        children: [
          if (conVolver && Navigator.of(context).canPop()) ...[
            IconButton(
              tooltip: 'Volver'.tr,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: tema.titleLarge!.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: colores.onSurface,
                  ),
                ),
                Text(
                  (real
                          ? 'El costo del envío es simulado.'
                          : 'Vista de prueba con datos simulados.')
                      .tr,
                  style: tema.bodySmall!.copyWith(
                    color: colores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _Etiqueta(
            !enLinea
                ? 'Inactivo'.tr
                : _ocupado
                ? 'En ruta · Activo'.tr
                : 'Activo'.tr,
            tono: !enLinea
                ? tonoRojo(context)
                : _ocupado
                ? tonoAmarillo(context)
                : null,
          ),
          const SizedBox(width: 4),
          InterruptorDisponible(valor: enLinea, alCambiar: alCambiarLinea),
          const SizedBox(width: 10),
          if (pestana == 1 && entrega != null) ...[
            _Etiqueta('Pedido #{0}'.trCon([entrega!.numero])),
            const SizedBox(width: 14),
          ],
          _PerfilEsquina(nombre: nombre, calificacion: calificacion),
        ],
      ),
    );
  }

  Widget _entregas(BuildContext context) {
    final entrega = this.entrega!;
    final colores = Theme.of(context).colorScheme;
    final letraBoton = Theme.of(context).textTheme.labelLarge!
        .copyWith(fontSize: 15, fontWeight: FontWeight.w700);
    final ficha = _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colores.primaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  color: colores.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _dato(context, 'Cliente:'.tr, entrega.cliente)),
              IconButton.filledTonal(
                tooltip: 'Contactar'.tr,
                onPressed: alContactar,
                icon: const LogoWhatsApp(),
              ),
            ],
          ),
          const Divider(height: 28),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Productos:'.tr, style: _tenue(context)),
                  for (final p in entrega.productos)
                    _fila(p.texto, dinero(p.centavos)),
                  if (entrega.notas.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    NotaEntrega(entrega.notas),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: 24),
          CobroEntrega(entrega),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: entregado ? null : alConfirmar,
              style: FilledButton.styleFrom(textStyle: letraBoton),
              icon: Icon(
                entregado ? Icons.check_rounded : Icons.arrow_forward_rounded,
              ),
              label: Text(entregado ? 'Entregado'.tr : 'Confirmar entrega'.tr),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: alReportar,
            style: TextButton.styleFrom(
              foregroundColor: tonoRojo(context).letra,
              backgroundColor: tonoRojo(context).fondo,
              textStyle: letraBoton,
              minimumSize: const Size.fromHeight(44),
            ),
            icon: const Icon(Icons.warning_amber_rounded),
            label: Text('Reportar un problema'.tr),
          ),
        ],
      ),
    );
    final recorrido = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: entrega.ruta.isEmpty
              // Un pedido real no trae mapa: solo la dirección escrita.
              ? Center(
                  child: Icon(
                    Icons.local_shipping_outlined,
                    size: 96,
                    color: colores.outline,
                  ),
                )
              : MapaReal(
                  key: ValueKey(entrega.numero),
                  puntos: entrega.ruta,
                  distancia: entrega.distancia,
                  minutos: entrega.minutos,
                  alto: double.infinity,
                ),
        ),
        const SizedBox(height: 14),
        _Tarjeta(
          child: Row(
            children: [
              Expanded(
                child: _parada(
                  context,
                  'Finca de origen:'.tr,
                  entrega.finca,
                  'Recogido'.tr,
                  true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: colores.outline,
                ),
              ),
              Expanded(
                child: _parada(
                  context,
                  'Destino:'.tr,
                  entrega.destino,
                  entregado ? 'Entregado'.tr : 'En camino'.tr,
                  entregado,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: recorrido),
        const SizedBox(width: 20),
        SizedBox(width: 360, child: ficha),
      ],
    );
  }

  Widget _ganancias(BuildContext context, {bool angosto = false}) {
    final colores = Theme.of(context).colorScheme;
    final semana = entregasSemanaEjemplo;
    final total = semana.fold(0, (suma, d) => suma + d.entregas);
    final mayor = semana.fold(1, (m, d) => d.entregas > m ? d.entregas : m);
    Widget cifra(String titulo, String valor, String detalle, [Tono? tono]) =>
        _Tarjeta(
          fondo: tono?.fondo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: _tenue(context)),
              Text(
                valor,
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tono?.letra ?? colores.primary,
                ),
              ),
              Text(detalle, style: _tenue(context)),
            ],
          ),
        );
    final cifras = [
      cifra(
        'Hoy'.tr,
        dinero(_ganadoHoy),
        '{0} entregas'.trCon([hoy.length]),
        tonoAmarillo(context),
      ),
      if (!real)
        cifra(
          'Semana de ejemplo'.tr,
          dinero(total * costoEnvioSimuladoCentavos),
          '{0} entregas'.trCon([total]),
        ),
      cifra(
        'Por entrega'.tr,
        dinero(costoEnvioSimuladoCentavos),
        'El costo del envío'.tr,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (angosto)
          for (final c in cifras)
            Padding(padding: const EdgeInsets.only(bottom: 10), child: c)
        else
          Row(
            children: [
              for (final (i, c) in cifras.indexed) ...[
                if (i > 0) const SizedBox(width: 16),
                Expanded(child: c),
              ],
            ],
          ),
        const SizedBox(height: 16),
        if (!real)
          _Tarjeta(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Ganancias de la semana de ejemplo'.tr,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final d in semana)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: angosto ? 3 : 8,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    dinero(
                                      d.entregas * costoEnvioSimuladoCentavos,
                                    ),
                                    style: _tenue(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  height: 140 * d.entregas / mayor,
                                  decoration: BoxDecoration(
                                    // El mejor día, en amarillo.
                                    color: d.entregas == mayor
                                        ? const Color(0xFFD99A00)
                                        : colores.primary,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(d.dia.tr, style: _tenue(context)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  TextStyle _tenue(BuildContext context) => Theme.of(context)
      .textTheme
      .bodyMedium!
      .copyWith(
        fontSize: 14,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );

  Widget _dato(BuildContext context, String titulo, String valor) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(titulo, style: _tenue(context)),
      Text(
        valor,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ],
  );

  Widget _fila(String texto, String valor, {bool fuerte = false}) {
    final estilo = TextStyle(
      fontSize: fuerte ? 17 : 15,
      fontWeight: fuerte ? FontWeight.w700 : FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: estilo)),
          Text(valor, style: estilo),
        ],
      ),
    );
  }

  Widget _parada(
    BuildContext context,
    String titulo,
    String lugar,
    String estado,
    bool hecho,
  ) {
    final colores = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          hecho ? Icons.check_circle_rounded : Icons.location_on_rounded,
          color: hecho ? colores.primary : tonoRojo(context).letra,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${titulo.replaceAll(':', '')} · $estado',
                style: _tenue(context),
              ),
              Text(
                lugar,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child, this.fondo});

  final Widget child;
  final Color? fondo;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: fondo ?? colores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant, width: 1.5),
      ),
      child: child,
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto, {this.tono});

  final String texto;
  final Tono? tono;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tono?.fondo ?? colores.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: tono?.letra ?? colores.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// El perfil, en la esquina. Igual que el del administrador: un círculo que
/// abre y cierra la cuenta.
class _PerfilEsquina extends StatelessWidget {
  const _PerfilEsquina({required this.nombre, required this.calificacion});

  /// El nombre con el que entró.
  final String nombre;
  final String calificacion;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final ingles = ControlIdioma.instancia.esIngles;
    final correo = ServicioCuentas.instancia.usuarioActual?.correo ?? '';
    final tenue = TextStyle(fontSize: 13, color: colores.onSurfaceVariant);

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

    return ValueListenableBuilder(
      valueListenable: AlmacenRepartidor.cambios,
      builder: (context, _, _) {
        final datos = AlmacenRepartidor.de(nombre);
        Widget circulo() =>
            AvatarRepartidor(nombre: datos.nombre, foto: datos.foto, radio: 18);
        return MenuAnchor(
          alignmentOffset: const Offset(0, 6),
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(
              colores.surfaceContainerLow,
            ),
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
                    'Repartidor de Surca'.tr,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colores.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      circulo(),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              datos.nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colores.primary,
                              ),
                            ),
                            for (final linea in [
                              if (correo.isNotEmpty) correo,
                              '${'Calificación'.tr}: $calificacion ★',
                              if (datos.celular.isNotEmpty) datos.celular,
                              if (datos.sector.isNotEmpty) datos.sector,
                            ])
                              Text(
                                linea,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tenue,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 20, color: colores.outlineVariant),
                  opcion(
                    'Editar perfil'.tr,
                    const Icon(Icons.edit_outlined, size: 19),
                    () => EditarPerfilRepartidor.abrir(context, nombre),
                    colores.onSurface,
                  ),
                  opcion(
                    oscuro ? 'Modo claro'.tr : 'Modo oscuro'.tr,
                    Icon(
                      oscuro
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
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
          builder: (context, menu, _) => IconButton(
            tooltip: 'Perfil'.tr,
            onPressed: () => menu.isOpen ? menu.close() : menu.open(),
            icon: circulo(),
          ),
        );
      },
    );
  }
}
