import 'package:flutter/material.dart';

import '../../data/servicio_cuentas.dart';
import '../boton_salir.dart';
import '../../l10n/traductor.dart';

/// Todo lo del perfil en un panel que se despliega desde el botón de la cuenta,
/// sin salir de la pantalla en la que se está.
class MenuCuenta extends StatelessWidget {
  const MenuCuenta({
    super.key,
    required this.cerrar,
    required this.alEditar,
    required this.alVerPedidos,
    required this.alVerFavoritos,
    required this.alConfigurar,
  });

  /// Cierra el panel antes de ir a otra parte.
  final VoidCallback cerrar;
  final VoidCallback alEditar;
  final VoidCallback alVerPedidos;
  final VoidCallback alVerFavoritos;
  final VoidCallback alConfigurar;

  void _ir(VoidCallback destino) {
    cerrar();
    destino();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ServicioCuentas.instancia.usuarioActual;
    if (usuario == null) return const SizedBox.shrink();
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final secundario = tema.textTheme.bodyMedium!.copyWith(
      fontSize: 13,
      color: colores.secondary,
    );

    return SizedBox(
      width: 330,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colores.primaryContainer,
                  child: Text(
                    usuario.nombre.isEmpty
                        ? '?'
                        : usuario.nombre.characters.first.toUpperCase(),
                    style: tema.textTheme.titleLarge!.copyWith(
                      color: colores.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        usuario.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tema.textTheme.titleMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colores.primary,
                        ),
                      ),
                      Text(
                        'Cuenta de {0}'.trCon([
                          usuario.rol.etiqueta.toLowerCase(),
                        ]),
                        style: secundario,
                      ),
                      if (usuario.correo.isNotEmpty)
                        Text(
                          usuario.correo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: secundario,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Editar perfil'.tr,
                  onPressed: () => _ir(alEditar),
                  icon: Icon(Icons.edit_rounded, color: colores.primary),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _Opcion(
            Icons.history_rounded,
            'Historial de Pedidos'.tr,
            () => _ir(alVerPedidos),
          ),
          _Opcion(
            Icons.favorite_rounded,
            'Mis Productos Favoritos'.tr,
            () => _ir(alVerFavoritos),
          ),
          _Opcion(
            Icons.settings_rounded,
            'Configuración'.tr,
            () => _ir(alConfigurar),
          ),
          const Divider(height: 1),
          _Opcion(
            Icons.logout_rounded,
            'Cerrar sesión'.tr,
            () => _ir(() => salirDeLaCuenta(context)),
          ),
        ],
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion(this.icono, this.texto, this.alPulsar);

  final IconData icono;
  final String texto;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icono, color: Theme.of(context).colorScheme.primary),
      title: Text(texto),
      onTap: alPulsar,
    );
  }
}
