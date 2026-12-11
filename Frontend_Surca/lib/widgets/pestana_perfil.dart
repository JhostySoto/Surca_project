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
    required this.alVerFavoritos,
    required this.alConfigurar,
    required this.alEditar,
  });

  final VoidCallback alVolver;
  final VoidCallback alVerPedidos;
  final VoidCallback alVerFavoritos;
  final VoidCallback alConfigurar;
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
        SizedBox(height: MediaQuery.sizeOf(context).height < 500 ? 20 : 44),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(22),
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
                    padding: const EdgeInsets.only(right: 8, bottom: 8),
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      child: Text(
                        nombre.isEmpty
                            ? '?'
                            : nombre.characters.first.toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 30,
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
                        iconSize: 18,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 36,
                          height: 36,
                        ),
                        style: IconButton.styleFrom(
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
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        fontSize: 21,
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
                          fontSize: 15,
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
                                  fontSize: 14,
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
        OpcionMenu(
          icono: Icons.favorite_rounded,
          texto: 'Mis Productos Favoritos'.tr,
          alPulsar: alVerFavoritos,
        ),
        OpcionMenu(
          icono: Icons.settings_rounded,
          texto: 'Configuración'.tr,
          alPulsar: alConfigurar,
        ),
        const OpcionModoOscuro(),
        const OpcionIdioma(),
        if (usuario != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => salirDeLaCuenta(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.secondary,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerLow,
              side: BorderSide(
                color: Theme.of(context).colorScheme.secondary,
                width: 1.5,
              ),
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

/// Fila grande de un menú: ícono en un cuadro verde, texto y flecha.
class OpcionMenu extends StatelessWidget {
  const OpcionMenu({
    super.key,
    required this.icono,
    required this.texto,
    required this.alPulsar,
  });

  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;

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
                  child: Text(
                    texto,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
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
