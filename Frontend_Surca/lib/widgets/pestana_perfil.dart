import 'package:flutter/material.dart';

import 'catalogo/riel_catalogo.dart';

import '../data/servicio_cuentas.dart';
import 'boton_salir.dart';
import 'opcion_modo_oscuro.dart';
import '../l10n/traductor.dart';
import 'boton_idioma.dart';

/// Datos de la cuenta y accesos a lo propio de la persona.
class PestanaPerfil extends StatelessWidget {
  const PestanaPerfil({
    super.key,
    required this.alVolver,
    required this.alVerPedidos,
    required this.alEditar,
  });

  final VoidCallback alVolver;
  final VoidCallback alVerPedidos;
  final VoidCallback alEditar;

  @override
  Widget build(BuildContext context) {
    final usuario = ServicioCuentas.instancia.usuarioActual;
    final nombre = usuario?.nombre ?? 'Sin sesión'.tr;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // En computadora la flecha está en la barra de arriba.
            if (!RielCatalogo.deComputadora(context))
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton.outlined(
                  tooltip: 'Volver al catálogo'.tr,
                  onPressed: alVolver,
                  style: IconButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.secondary,
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      width: 1.5,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            Text(
              'Mi Perfil'.tr,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        // Deja ver el paisaje del fondo antes de la tarjeta.
        SizedBox(height: MediaQuery.sizeOf(context).height < 500 ? 20 : 60),
        Container(
          // Compacta para que las opciones de abajo se vean sin bajar tanto.
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Padding(
                    // Lugar para que el lápiz sobresalga del círculo.
                    padding: const EdgeInsets.only(right: 10, bottom: 6),
                    child: CircleAvatar(
                      radius: 26,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      child: Text(
                        nombre.isEmpty
                            ? '?'
                            : nombre.characters.first.toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  if (usuario != null)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: IconButton.filled(
                        tooltip: 'Editar perfil'.tr,
                        onPressed: alEditar,
                        iconSize: 12,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 24,
                          height: 24,
                        ),
                        style: IconButton.styleFrom(
                          // Sin el margen táctil extra, para que quede en la
                          // esquina del círculo y no tape la inicial.
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary,
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onPrimary,
                          side: BorderSide(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerLow,
                            width: 2,
                          ),
                        ),
                        icon: const Icon(Icons.edit_rounded),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: 17,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    if (usuario != null) ...[
                      Text(
                        'Cuenta de {0}'.trCon([
                          usuario.rol.etiqueta.toLowerCase(),
                        ]),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                      for (final dato in [
                        usuario.correo,
                        usuario.telefono,
                        usuario.sector,
                      ])
                        if (dato.isNotEmpty)
                          Text(
                            dato,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium!
                                .copyWith(
                                  fontSize: 12.5,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondary,
                                ),
                          ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        OpcionMenu(
          icono: Icons.history_rounded,
          texto: 'Historial de Pedidos'.tr,
          alPulsar: alVerPedidos,
        ),
        const OpcionModoOscuro(),
        const OpcionIdioma(),
        if (usuario != null) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            key: const Key('boton_cerrar_sesion'),
            onPressed: () => salirDeLaCuenta(context),
            style: OutlinedButton.styleFrom(
              // Rojizo para que se distinga de las demás opciones.
              foregroundColor: _rojoSalir(context),
              backgroundColor: _rojoSalir(context).withValues(alpha: 0.08),
              side: BorderSide(color: _rojoSalir(context), width: 1.5),
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: Text(
              'Cerrar sesión'.tr,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ],
    );
  }
}

/// Rojo ladrillo del botón de salir; más claro en modo oscuro.
Color _rojoSalir(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFEF8A7E)
    : const Color(0xFFB3372B);

/// Fila grande de un menú: ícono en un cuadro verde, texto y flecha.
class OpcionMenu extends StatelessWidget {
  const OpcionMenu({
    super.key,
    required this.icono,
    required this.texto,
    required this.alPulsar,
    this.detalle,
  });

  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;

  /// Explicación bajo el texto (computadora).
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    final borde = BorderRadius.circular(20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: borde,
          side: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: borde,
          onTap: alPulsar,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer
                        .withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icono,
                    size: 30,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texto,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      if (detalle != null)
                        Text(
                          detalle!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
