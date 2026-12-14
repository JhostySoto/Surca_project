import 'package:flutter/material.dart';

import '../../data/servicio_cuentas.dart';
import '../boton_salir.dart';
import '../opcion_modo_oscuro.dart';
import '../../l10n/traductor.dart';
import '../boton_idioma.dart';

/// La sección Perfil del administrador: su cuenta y la salida.
class VistaPerfilAdmin extends StatelessWidget {
  const VistaPerfilAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final usuario = ServicioCuentas.instancia.usuarioActual;
    final nombre = usuario?.nombre ?? 'Sin sesión'.tr;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colores.surfaceContainerLow,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: colores.outlineVariant, width: 1.5),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: colores.primaryContainer,
                child: Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 34,
                  color: colores.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: colores.primary,
                      ),
                    ),
                    Text(
                      'Administrador de Surca'.tr,
                      style: TextStyle(fontSize: 15, color: colores.secondary),
                    ),
                    if (usuario != null && usuario.correo.isNotEmpty)
                      Text(
                        usuario.correo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          color: colores.secondary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const OpcionModoOscuro(),
        const OpcionIdioma(),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: () => salirDeLaCuenta(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: colores.secondary,
            backgroundColor: colores.surfaceContainerLow,
            side: BorderSide(color: colores.secondary, width: 1.5),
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
    );
  }
}
