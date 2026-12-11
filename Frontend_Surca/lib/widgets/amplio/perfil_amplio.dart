import 'package:flutter/material.dart';

import '../../models/usuario.dart';
import '../formulario_cuenta.dart';
import '../productor/fondo_acuarela.dart';
import 'comunes.dart';
import '../../l10n/traductor.dart';

/// "Editar perfil" en computadora: a la izquierda quién es la persona y a la
/// derecha sus datos para cambiarlos.
class PerfilAmplio extends StatelessWidget {
  const PerfilAmplio({
    super.key,
    required this.barra,
    required this.formulario,
    required this.usuario,
    required this.nombre,
    required this.telefono,
    required this.sector,
    required this.campoNombre,
    required this.campoTelefono,
    required this.campoSector,
    required this.campoCorreo,
    required this.enviando,
    required this.alGuardar,
  });

  final Widget barra;
  final GlobalKey<FormState> formulario;
  final Usuario usuario;
  final TextEditingController nombre;
  final TextEditingController telefono;
  final TextEditingController sector;
  final Widget campoNombre;
  final Widget campoTelefono;
  final Widget campoSector;
  final Widget campoCorreo;
  final bool enviando;
  final VoidCallback alGuardar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        barra,
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const FondoAcuarela(),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1060),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MigasYTitulo(
                          migas: 'Catálogo  /  Editar perfil'.tr,
                          titulo: 'Editar perfil'.tr,
                        ),
                        const SizedBox(height: 28),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 330, child: _resumen(context)),
                            const SizedBox(width: 24),
                            Expanded(child: _datos(context)),
                          ],
                        ),
                      ],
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

  /// Se actualiza mientras se escribe.
  Widget _resumen(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: Listenable.merge([nombre, telefono, sector]),
      builder: (context, _) {
        final escrito = nombre.text.trim();
        final datos = [
          ('Nombre'.tr, escrito.isNotEmpty),
          ('Teléfono'.tr, telefono.text.trim().isNotEmpty),
          ('Sector o barrio'.tr, sector.text.trim().isNotEmpty),
        ];
        final listos = datos.where((d) => d.$2).length;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: cajaAmplia(context),
          child: Column(
            children: [
              CircleAvatar(
                radius: 56,
                backgroundColor: colores.primaryContainer,
                child: Text(
                  escrito.isEmpty
                      ? '?'
                      : escrito.characters.first.toUpperCase(),
                  style: tema.displaySmall!.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colores.primary,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                escrito.isEmpty ? 'Tu nombre'.tr : escrito,
                textAlign: TextAlign.center,
                style: tema.titleLarge!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Cuenta de {0}'.trCon([usuario.rol.etiqueta.toLowerCase()]),
                style: tema.bodyMedium!.copyWith(color: colores.secondary),
              ),
              Text(
                usuario.correo,
                textAlign: TextAlign.center,
                style: tema.bodyMedium!.copyWith(color: colores.secondary),
              ),
              const Divider(height: 36),
              Text(
                'Perfil completo: {0} de {1} datos'.trCon([
                  listos,
                  datos.length,
                ]),
                style: tema.titleSmall,
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: listos / datos.length,
                  minHeight: 10,
                  backgroundColor: colores.outlineVariant,
                ),
              ),
              const SizedBox(height: 12),
              for (final (texto, listo) in datos)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(
                        listo
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 20,
                        color: listo ? colores.primary : colores.secondary,
                      ),
                      const SizedBox(width: 10),
                      Text(texto, style: tema.bodyMedium),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _datos(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final tema = Theme.of(context).textTheme;

    Widget encabezado(IconData icono, String titulo, String detalle) => Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: colores.primaryContainer,
          child: Icon(icono, color: colores.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: tema.titleMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colores.primary,
                ),
              ),
              Text(
                detalle,
                style: tema.bodyMedium!.copyWith(color: colores.secondary),
              ),
            ],
          ),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: cajaAmplia(context),
      child: Form(
        key: formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            encabezado(
              Icons.badge_outlined,
              'Datos personales'.tr,
              'Así te reconoce el productor en tus pedidos.'.tr,
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: campoNombre),
                const SizedBox(width: 16),
                Expanded(child: campoTelefono),
              ],
            ),
            const SizedBox(height: 16),
            campoSector,
            const Divider(height: 40),
            encabezado(
              Icons.lock_outline_rounded,
              'Tu cuenta'.tr,
              'Con este correo inicias sesión.'.tr,
            ),
            const SizedBox(height: 18),
            campoCorreo,
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => verAvisoDatos(context),
                      icon: const Icon(Icons.shield_outlined),
                      label: FittedBox(
                        // Siempre en una sola línea; si falta sitio se achica.
                        fit: BoxFit.scaleDown,
                        child: Text('Cómo usamos tus datos'.tr, maxLines: 1),
                      ),
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(140, 60),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text('Cancelar'.tr),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 240,
                  child: BotonEnviar(
                    texto: 'Guardar cambios'.tr,
                    enviando: enviando,
                    alPulsar: alGuardar,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
