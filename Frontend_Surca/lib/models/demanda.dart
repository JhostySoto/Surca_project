import '../l10n/traductor.dart';

/// Cantidad estimada para una semana.
class SemanaEstimada {
  const SemanaEstimada({required this.inicio, required this.cantidad});

  factory SemanaEstimada.fromJson(Map<String, dynamic> json) => SemanaEstimada(
    inicio: DateTime.parse(json['semana_inicio'] as String),
    cantidad: (json['cantidad_estimada'] as num).toDouble(),
  );

  final DateTime inicio;
  final double cantidad;
}

/// Cómo viene una semana comparada con lo que normalmente se pide.
enum NivelDemanda {
  alta('Semana alta'),
  normal('Semana normal'),
  baja('Semana baja');

  const NivelDemanda(this._etiqueta);

  final String _etiqueta;
  String get etiqueta => _etiqueta.tr;
}

/// Respuesta de GET /api/demanda?producto=&semanas=2
class DemandaEstimada {
  const DemandaEstimada({
    required this.producto,
    required this.imagen,
    required this.unidad,
    required this.generadoEn,
    required this.semanas,
    this.anteriores = const [],
    this.aviso = '',
  });

  factory DemandaEstimada.fromJson(Map<String, dynamic> json) =>
      DemandaEstimada(
        producto: json['producto'] as String,
        imagen: json['imagen'] as String,
        unidad: json['unidad'] as String,
        generadoEn: DateTime.parse(json['generado_en'] as String),
        semanas: (json['semanas'] as List<dynamic>)
            .map((s) => SemanaEstimada.fromJson(s as Map<String, dynamic>))
            .toList(),
        anteriores: (json['semanas_anteriores'] as List<dynamic>? ?? [])
            .map((s) => SemanaEstimada.fromJson(s as Map<String, dynamic>))
            .toList(),
      );

  final String producto;
  final String imagen;
  final String unidad;
  final DateTime generadoEn;

  /// Semanas estimadas, de la más cercana a la más lejana.
  final List<SemanaEstimada> semanas;

  /// Lo que hay que saber de la cifra, por ejemplo que es simulada.
  final String aviso;

  /// Lo que se pidió en las semanas anteriores.
  final List<SemanaEstimada> anteriores;

  /// Promedio de las semanas anteriores (la línea base del modelo).
  double get promedio => anteriores.isEmpty
      ? 0
      : anteriores.fold(0.0, (suma, s) => suma + s.cantidad) /
            anteriores.length;

  /// Unidades estimadas sumando todas las semanas.
  int get total => semanas.fold(0, (suma, s) => suma + s.cantidad.round());

  /// Cambio de una semana frente al promedio, en porcentaje.
  int cambio(SemanaEstimada semana) =>
      promedio == 0 ? 0 : ((semana.cantidad / promedio - 1) * 100).round();

  /// Alta o baja cuando se aleja 15 % o más del promedio.
  NivelDemanda nivel(SemanaEstimada semana) {
    final c = cambio(semana);
    if (c >= 15) return NivelDemanda.alta;
    if (c <= -15) return NivelDemanda.baja;
    return NivelDemanda.normal;
  }
}

/// Fecha corta en español, por ejemplo "30 nov".
String fechaCorta(DateTime fecha) {
  const meses = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return ControlIdioma.instancia.esIngles
      ? '${months[fecha.month - 1]} ${fecha.day}'
      : '${fecha.day} ${meses[fecha.month - 1]}';
}
