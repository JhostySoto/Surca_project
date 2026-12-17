import 'package:flutter/material.dart';

import '../../data/servicio_cuentas.dart';
import '../../screens/datos_bancarios_screen.dart';
import '../aviso_flotante.dart';
import '../amplio/comunes.dart';
import '../boton_salir.dart';
import '../catalogo/riel_catalogo.dart';
import '../opcion_modo_oscuro.dart';
import '../pestana_perfil.dart' show OpcionMenu;
import 'encabezado_productor.dart';
import '../../l10n/traductor.dart';
import '../boton_idioma.dart';

/// La sección Perfil del productor: sus datos, su local y la salida.
class PestanaPerfilProductor extends StatelessWidget {
  const PestanaPerfilProductor({super.key, required this.alEditarLocal});

  final VoidCallback alEditarLocal;

  void _datosBancarios(BuildContext context) {
    final local = ServicioCuentas.instancia.perfilProductor;
    if (local == null) {
      mostrarAvisoFlotante(
        context,
        'Primero completa los datos de tu local.'.tr,
        tipo: TipoAviso.info,
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => DatosBancariosScreen(nombreLocal: local.nombreLocal),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (RielCatalogo.deComputadora(context)) return _amplio(context);
    final colores = Theme.of(context).colorScheme;
    final usuario = ServicioCuentas.instancia.usuarioActual;
    final local = ServicioCuentas.instancia.perfilProductor;
    final nombre = usuario?.nombre ?? 'Sin sesión'.tr;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        EncabezadoProductor(titulo: 'Mi perfil'.tr),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      child: Text(
                        nombre.isEmpty
                            ? '?'
                            : nombre.characters.first.toUpperCase(),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: colores.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: colores.primary,
                            ),
                          ),
                          Text(
                            local == null
                                ? 'Cuenta de productor'.tr
                                : '{0} · Productor de Loja'.trCon([
                                    local.nombreLocal,
                                  ]),
                            style: TextStyle(
                              fontSize: 15,
                              color: colores.secondary,
                            ),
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
              OpcionMenu(
                icono: Icons.storefront_outlined,
                texto: 'Datos de mi local'.tr,
                alPulsar: alEditarLocal,
              ),
              OpcionMenu(
                icono: Icons.account_balance_outlined,
                texto: 'Datos para transferencias'.tr,
                alPulsar: () => _datosBancarios(context),
              ),
              const OpcionModoOscuro(),
              const OpcionIdioma(),
              if (usuario != null) ...[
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
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// En computadora: la ficha a la izquierda y las opciones a la derecha.
  Widget _amplio(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final usuario = ServicioCuentas.instancia.usuarioActual;
    final local = ServicioCuentas.instancia.perfilProductor;
    final nombre = usuario?.nombre ?? 'Sin sesión'.tr;
    final suave = TextStyle(fontSize: 15, color: colores.secondary);

    Widget grupo(String texto) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: colores.secondary,
        ),
      ),
    );

    final ficha = Container(
      width: 340,
      padding: const EdgeInsets.all(24),
      decoration: cajaAmplia(context),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: colores.primaryContainer,
            child: Text(
              nombre.isEmpty ? '?' : nombre.characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: colores.primary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            nombre,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colores.primary,
            ),
          ),
          Text(
            local == null
                ? 'Cuenta de productor'.tr
                : '{0} · Productor de Loja'.trCon([local.nombreLocal]),
            textAlign: TextAlign.center,
            style: suave,
          ),
          if (usuario != null && usuario.correo.isNotEmpty)
            Text(usuario.correo, textAlign: TextAlign.center, style: suave),
          const Divider(height: 32),
          if (local != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Ubicación: {0}'.trCon([local.origen])),
            ),
          if (usuario != null) ...[
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => salirDeLaCuenta(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: colores.secondary,
                side: BorderSide(color: colores.secondary, width: 1.5),
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: Text('Cerrar sesión'.tr),
            ),
          ],
        ],
      ),
    );

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        EncabezadoProductor(titulo: 'Mi perfil'.tr),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ficha,
              const SizedBox(width: 28),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    grupo('Negocio y pagos'.tr),
                    OpcionMenu(
                      icono: Icons.storefront_outlined,
                      texto: 'Datos de mi local'.tr,
                      detalle: 'El nombre y el origen de tu producción.'.tr,
                      alPulsar: alEditarLocal,
                    ),
                    OpcionMenu(
                      icono: Icons.account_balance_outlined,
                      texto: 'Datos para transferencias'.tr,
                      detalle: 'La cuenta donde recibes tus pagos.'.tr,
                      alPulsar: () => _datosBancarios(context),
                    ),
                    grupo('Preferencias de la app'.tr),
                    OpcionModoOscuro(detalle: 'Cambiar al tema de noche'.tr),
                    const OpcionIdioma(detalle: 'Change app language'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
