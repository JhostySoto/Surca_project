import 'package:flutter/material.dart';

import '../data/servicio_cuentas.dart';
import '../theme/app_theme.dart';
import 'boton_salir.dart';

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
    final nombre = usuario?.nombre ?? 'Sin sesión';
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton.outlined(
                tooltip: 'Volver al catálogo',
                onPressed: alVolver,
                style: IconButton.styleFrom(
                  foregroundColor: SurcaColors.marron,
                  side: const BorderSide(color: SurcaColors.borde, width: 1.5),
                ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            const Text(
              'Mi Perfil',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: SurcaColors.verdeOscuro,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SurcaColors.blanco,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: SurcaColors.borde, width: 1.5),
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
                      backgroundColor: SurcaColors.verdeSuave,
                      child: Text(
                        nombre.isEmpty
                            ? '?'
                            : nombre.characters.first.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: SurcaColors.verdeOscuro,
                        ),
                      ),
                    ),
                  ),
                  if (usuario != null)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: IconButton.filled(
                        tooltip: 'Editar perfil',
                        onPressed: alEditar,
                        iconSize: 18,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 36,
                          height: 36,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: SurcaColors.verdeOscuro,
                          foregroundColor: SurcaColors.crema,
                          side: const BorderSide(
                            color: SurcaColors.blanco,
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
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                        color: SurcaColors.verdeOscuro,
                      ),
                    ),
                    if (usuario != null) ...[
                      Text(
                        'Cuenta de ${usuario.rol.etiqueta.toLowerCase()}',
                        style: const TextStyle(
                          fontSize: 15,
                          color: SurcaColors.marron,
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
                            style: const TextStyle(
                              fontSize: 14,
                              color: SurcaColors.marron,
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
          texto: 'Historial de Pedidos',
          alPulsar: alVerPedidos,
        ),
        OpcionMenu(
          icono: Icons.favorite_rounded,
          texto: 'Mis Productos Favoritos',
          alPulsar: alVerFavoritos,
        ),
        OpcionMenu(
          icono: Icons.settings_rounded,
          texto: 'Configuración',
          alPulsar: alConfigurar,
        ),
        if (usuario != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => salirDeLaCuenta(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: SurcaColors.marron,
              backgroundColor: SurcaColors.blanco,
              side: const BorderSide(color: SurcaColors.marron, width: 1.5),
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
              'Cerrar sesión',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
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
        color: SurcaColors.blanco,
        shape: RoundedRectangleBorder(
          borderRadius: borde,
          side: const BorderSide(color: SurcaColors.borde, width: 1.5),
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
                    color: SurcaColors.verdeSuave.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icono, size: 30, color: SurcaColors.verdeOscuro),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    texto,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B1B18),
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: SurcaColors.marron,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
