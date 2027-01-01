import 'package:flutter/material.dart';

import '../../data/api_admin.dart';
import '../../l10n/traductor.dart';

/// Todo lo que muestra el panel. Se pide junto, así los contadores del menú
/// coinciden con las listas y cambiar de sección no espera.
class DatosAdmin {
  const DatosAdmin({
    required this.resumen,
    required this.usuarios,
    required this.productos,
    required this.pedidos,
    required this.acciones,
    this.alertas = const [],
    this.estimaciones = const [],
  });

  final List<Fila> alertas;
  final List<Fila> estimaciones;

  final Fila resumen;
  final List<Fila> usuarios;
  final List<Fila> productos;
  final List<Fila> pedidos;
  final List<Fila> acciones;

  static Future<DatosAdmin> pedir(ApiAdmin api) async {
    final resumen = api.resumen();
    // Future.wait entrega el error original, con su mensaje para la persona.
    final partes = await Future.wait([
      resumen.then((r) => [r]),
      api.usuarios(),
      api.productos(),
      api.pedidos(),
      api.acciones(),
      api.alertas(),
      api.repartidores(),
      api.estimaciones(),
    ]);
    // Cada repartidor lleva los datos de su revisión junto a la cuenta.
    final revisiones = {for (final r in partes[6]) r['id']: r};
    return DatosAdmin(
      resumen: partes[0].first,
      usuarios: [
        for (final u in partes[1])
          revisiones[u['id']] == null
              ? u
              : {...u, 'reparto': revisiones[u['id']]},
      ],
      productos: partes[2],
      pedidos: partes[3],
      acciones: partes[4],
      alertas: partes[5],
      estimaciones: partes[7],
    );
  }

  int get porRevisar => usuarios
      .where((u) => (u['reparto'] as Map?)?['revision'] == 'pendiente')
      .length;

  int get porAtender => pedidos.where((p) => p['estado'] == 'enviado').length;
}

String dolares(Object? centavos) =>
    '\$${((centavos as num) / 100).toStringAsFixed(2).replaceAll('.', ',')}';

String _dos(int n) => n.toString().padLeft(2, '0');

DateTime? _momento(Object? texto) => DateTime.tryParse('$texto')?.toLocal();

String fechaCorta(Object? texto) {
  final f = _momento(texto);
  return f == null ? '' : '${_dos(f.day)}/${_dos(f.month)}/${f.year}';
}

/// "Hoy 19:22", "Ayer 16:40" o la fecha con la hora.
String fechaConHora(Object? texto) {
  final f = _momento(texto);
  if (f == null) return '';
  final hora = '${_dos(f.hour)}:${_dos(f.minute)}';
  final ahora = DateTime.now();
  final atras = DateTime.utc(
    ahora.year,
    ahora.month,
    ahora.day,
  ).difference(DateTime.utc(f.year, f.month, f.day)).inDays;
  return switch (atras) {
    0 => 'Hoy {0}'.trCon([hora]),
    1 => 'Ayer {0}'.trCon([hora]),
    _ => '${_dos(f.day)}/${_dos(f.month)}/${f.year} $hora',
  };
}

/// Si la fecha cae en los últimos [dias] días, contando hoy. Sin [dias], todas.
bool enLosUltimos(int? dias, Object? texto) {
  if (dias == null) return true;
  final f = _momento(texto);
  if (f == null) return false;
  final ahora = DateTime.now();
  return !f.isBefore(DateTime(ahora.year, ahora.month, ahora.day - dias + 1));
}

/// Nombre y colores de cada estado de un pedido.
class EstadoPedido {
  const EstadoPedido(this.nombre, this.plural, this.barra, this.texto);

  final String nombre;
  final String plural;

  /// Para gráficos y fondos.
  final Color barra;

  /// Para letras: se lee bien sobre la tarjeta.
  final Color texto;

  static Map<String, EstadoPedido> todos(BuildContext context) {
    final noche = Theme.of(context).brightness == Brightness.dark;
    Color c(int claro, int oscuro) => Color(noche ? oscuro : claro);
    return {
      'entregado': EstadoPedido(
        'Entregado'.tr,
        'Entregados'.tr,
        c(0xFF1F4D2E, 0xFF9FCB8F),
        c(0xFF1F4D2E, 0xFF9FCB8F),
      ),
      'enviado': EstadoPedido(
        'Enviado'.tr,
        'Enviados'.tr,
        c(0xFFB9803A, 0xFFD9A766),
        c(0xFF7A4E14, 0xFFE3BC87),
      ),
      'confirmado': EstadoPedido(
        'Confirmado'.tr,
        'Confirmados'.tr,
        c(0xFF8DB580, 0xFF5E8A55),
        c(0xFF3E6B36, 0xFFB4D3A9),
      ),
      'rechazado': EstadoPedido(
        'Rechazado'.tr,
        'Rechazados'.tr,
        c(0xFFC4553B, 0xFFD9705F),
        c(0xFFA23A24, 0xFFEF9A8E),
      ),
    };
  }
}

/// Rojo de "Cerrar sesión", "Desactivar" y "Ocultar".
Color rojoAdmin(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFFEF8A7E)
    : const Color(0xFFB3372B);
